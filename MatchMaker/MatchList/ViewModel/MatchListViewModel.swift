//
//  MatchListViewModel.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import Combine
import Foundation

@MainActor
class MatchListViewModel: ObservableObject {
    @Published var profileList: [ProfileUserData] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()
    private let coreDataManager = CoreDataManager.shared
    private var currentPage = 1
    private var isLastPage = false

    init() {}

    func getMatchList(isNextPage: Bool = false) {
        isLoading = true
        errorMessage = nil

        NetworkManager.shared.getData(from: .matchList(page: currentPage, results: 10, seed: "abc"), type: ProfileUserDataList.self)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] dataList in
                guard let self = self else { return }

                if dataList.results.isEmpty {
                    self.isLastPage = true
                } else {
                    self.currentPage += 1
                    
                    Task {
                        var updatedProfiles: [ProfileUserData] = []

                        ///merge core date state with result
                        await withTaskGroup(of: ProfileUserData?.self) { group in
                            for profile in dataList.results {
                                group.addTask {
                                    guard let idValue = profile.id?.value, !idValue.isEmpty else { return nil }

                                    if let status = await self.coreDataManager.getProfileStatus(by: idValue) {
                                        var updated = profile
                                        updated.isAccepted = status.isAccepted
                                        updated.isRejected = status.isRejected
                                        return updated
                                    } else {
                                        return profile
                                    }
                                }
                            }

                            for await result in group {
                                if let profile = result {
                                    updatedProfiles.append(profile)
                                }
                            }
                        }

                        ///check for duplicates and remove if any
                        let newProfiles = updatedProfiles.filter { profile in
                            guard let id = profile.id?.value else { return false }
                            return !self.profileList.contains { $0.id?.value == id }
                        }

                        if isNextPage {
                            ///append data to profile list
                            self.profileList.append(contentsOf: newProfiles)
                        } else {
                            ///set initial data to profile list
                            self.profileList = newProfiles
                        }

                        ///adding to core data
                        await self.coreDataManager.saveProfiles(newProfiles)
                    }
                }
            }
            .store(in: &cancellables)
    }

    ///update profile status accept/reject
    func updateProfile(_ profile: ProfileUserData, isAccepted: Bool = false, isRejected: Bool = false) {
        if let index = self.profileList.firstIndex(of: profile) {
            self.profileList[index].isAccepted = isAccepted
            self.profileList[index].isRejected = isRejected
        }

        Task {
            await coreDataManager.updateProfileStatusInCoreData(profile, isAccepted: isAccepted, isRejected: isRejected)
        }
    }
}


