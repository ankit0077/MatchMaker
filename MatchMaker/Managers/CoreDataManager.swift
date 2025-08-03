//
//  CoreDataManager.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 03/08/25.
//

import Foundation
import CoreData
import SwiftUI

actor CoreDataManager {
    static let shared = CoreDataManager()

    private let container: NSPersistentContainer

    private var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    init() {
        container = NSPersistentContainer(name: "ProfileListModel")
        container.loadPersistentStores { description, error in
            if let error = error {
                print("ERROR LOADING CORE DATA. \(error.localizedDescription)")
            }
        }
    }

    ///checking if has stored profile in core data
    func hasSavedUsers() async -> Bool {
        let fetchRequest: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
        do {
            return try viewContext.count(for: fetchRequest) > 0
        } catch {
            print("Core Data count fetch error: \(error)")
            return false
        }
    }
    
    ///fetch user profile and add to ProfileUserData model
    func fetchProfiles() async -> [ProfileUserData] {
        let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()

        do {
            let results = try viewContext.fetch(request)

            return results.compactMap { entity in
                ///Ensure all required nested entities exist
                guard
                    let nameEntity = entity.name,
                    let idEntity = entity.idData,
                    let pictureEntity = entity.picture,
                    let dobEntity = entity.dob,
                    let locationEntity = entity.location,
                    let streetEntity = locationEntity.street
                else {
                    return nil
                }

                ///Map Core Data entities to models
                let nameData = NameData(title: nameEntity.title, first: nameEntity.first, last: nameEntity.last)
                let idData = IdDataValue(name: idEntity.name, value: idEntity.value)
                let pictureData = PictureData(large: pictureEntity.large)
                let dobData = DobData(age: Int(dobEntity.age))
                let streetData = StreetData(number: Int(streetEntity.number), name: streetEntity.name)
                let locationData = LocationData(
                    street: streetData,
                    city: locationEntity.city,
                    state: locationEntity.state,
                    country: locationEntity.country
                )

                ///returing fetched and mapped data
                return ProfileUserData(
                    isAccepted: entity.isAccepted,
                    isRejected: entity.isRejected,
                    gender: entity.gender,
                    name: nameData,
                    id: idData,
                    picture: pictureData,
                    location: locationData,
                    dob: dobData
                )
            }
        } catch {
            print("Core Data fetch error: \(error.localizedDescription)")
            return []
        }
    }

    ///save profile to core data
    func saveProfiles(_ profiles: [ProfileUserData]) async {
        await container.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy

            for profile in profiles {
                guard let idValue = profile.id?.value, !idValue.isEmpty else {
                    continue ///skip if profile id is nil or empty
                }

                let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
                request.predicate = NSPredicate(format: "idData.value == %@", idValue)

                do {
                    let existing = try context.fetch(request)
                    if !existing.isEmpty {
                        continue ///skip is profile allready exists
                    }

                    ///create new UserProfile entity
                    let entity = UserProfile(context: context)
                    entity.isAccepted = profile.isAccepted ?? false
                    entity.isRejected = profile.isRejected ?? false
                    entity.gender = profile.gender

                    ///map name entity
                    if let name = profile.name {
                        let nameEntity = Name(context: context)
                        nameEntity.title = name.title
                        nameEntity.first = name.first
                        nameEntity.last = name.last
                        entity.name = nameEntity
                    }

                    ///map id entity
                    if let id = profile.id {
                        let idEntity = IdDataCore(context: context)
                        idEntity.name = id.name
                        idEntity.value = id.value
                        entity.idData = idEntity
                    }

                    ///map picture entity
                    if let picture = profile.picture {
                        let picEntity = Picture(context: context)
                        picEntity.large = picture.large
                        entity.picture = picEntity
                    }

                    ///map dob entity
                    if let dob = profile.dob {
                        let dobEntity = Dob(context: context)
                        dobEntity.age = Int16(dob.age ?? 0)
                        entity.dob = dobEntity
                    }

                    ///map location entity
                    if let location = profile.location {
                        let locationEntity = Location(context: context)
                        locationEntity.city = location.city
                        locationEntity.state = location.state
                        locationEntity.country = location.country

                        if let street = location.street {
                            let streetEntity = Street(context: context)
                            streetEntity.name = street.name
                            streetEntity.number = Int32(street.number ?? 0)
                            locationEntity.street = streetEntity
                        }

                        entity.location = locationEntity
                    }

                } catch {
                    print("Core Data save check failed: \(error)")
                }
            }

            ///Save all inserted objects
            do {
                try context.save()
            } catch {
                print("Background context save failed: \(error)")
            }
        }
    }

    ///Clear all saved UserProfile entries from Core Data used for testing
    func clearAllProfiles() async {
        let request: NSFetchRequest<NSFetchRequestResult> = UserProfile.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)

        do {
            try container.persistentStoreCoordinator.execute(deleteRequest, with: viewContext)
        } catch {
            print("Core Data delete error: \(error)")
        }
    }

    ///Update isAccepted or isRejected status for a specific profil
    func updateProfileStatusInCoreData(_ profile: ProfileUserData, isAccepted: Bool = false, isRejected: Bool = false) async {
        await container.performBackgroundTask { context in
            guard let idValue = profile.id?.value, !idValue.isEmpty else {
                return
            }

            let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
            request.predicate = NSPredicate(format: "idData.value == %@", idValue)

            do {
                if let entity = try context.fetch(request).first {
                    entity.isAccepted = isAccepted
                    entity.isRejected = isRejected
                    try context.save()
                }
            } catch {
                print("Core Data update failed: \(error)")
            }
        }
    }

    ///Get saved acceptance/rejection status for a profile by ID
    func getProfileStatus(by idValue: String) async -> (isAccepted: Bool, isRejected: Bool)? {
        guard !idValue.isEmpty else { return nil }

        return await withCheckedContinuation { continuation in
            container.performBackgroundTask { context in
                let request: NSFetchRequest<UserProfile> = UserProfile.fetchRequest()
                request.predicate = NSPredicate(format: "idData.value == %@", idValue)

                do {
                    if let result = try context.fetch(request).first {
                        continuation.resume(returning: (result.isAccepted, result.isRejected))
                    } else {
                        continuation.resume(returning: nil)
                    }
                } catch {
                    print("Core Data fetch status error: \(error)")
                    continuation.resume(returning: nil)
                }
            }
        }
    }
}
