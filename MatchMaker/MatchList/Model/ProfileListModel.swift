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
    let id : IdData?
    let picture : PictureData?
    let location : LocationData?
    let dob: DobData?
}

struct NameData : Decodable, Hashable {
    let title, first, last : String?
}

struct IdData : Decodable, Hashable {
    let name, value: String?
}

struct PictureData : Decodable, Hashable {
    let large, medium, thumbnail : String?
}

struct LocationData : Decodable, Hashable {
    let street : StreetData?
    let city, state, country : String?
    let postcode : StringCodable?
}

struct StreetData : Decodable, Hashable {
    let number : Int?
    let name : String?
}

struct DobData : Decodable, Hashable {
    let age: Int?
}

struct StringCodable: Codable, Hashable {
    let value: String

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = String(int)
        } else {
            throw DecodingError.typeMismatch(
                String.self,
                DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Expected String or Int")
            )
        }
    }

    init(value: String) {
        self.value = value
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}

extension StringCodable {
    init(_ string: String) {
        self.init(value: string)
    }
}
