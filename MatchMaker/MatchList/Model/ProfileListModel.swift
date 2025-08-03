//
//  MatchListModel.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

struct ProfileUserDataList : Decodable, Hashable {
    var results : [ProfileUserData]
}

struct ProfileUserData : Decodable, Identifiable, Hashable {
    var isAccepted: Bool?
    var isRejected: Bool?
    let gender : String?
    let name : NameData?
    let id : IdDataValue?
    let picture : PictureData?
    let location : LocationData?
    let dob: DobData?
}

struct NameData : Decodable, Hashable {
    let title, first, last : String?
}

struct IdDataValue : Decodable, Hashable {
    let name, value: String?
}

struct PictureData : Decodable, Hashable {
    let large : String?
}

struct LocationData : Decodable, Hashable {
    let street : StreetData?
    let city, state, country : String?
}

struct StreetData : Decodable, Hashable {
    let number : Int?
    let name : String?
}

struct DobData : Decodable, Hashable {
    let age: Int?
}
