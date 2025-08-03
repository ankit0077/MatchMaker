//
//  EndPointEnum.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import Foundation

//private let baseURL = "https://randomuser.me/api/?"
private let baseURL = "https://randomuser.me/api/"

enum EndPoint {
    case matchList(page: Int, results: Int, seed: String)
    
    var url: URL? {
        switch self {
        case .matchList(page: let page, results: let results, seed: let seed):
            var compontents = URLComponents(string: baseURL)
            compontents?.queryItems = [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "results", value: "\(results)"),
                URLQueryItem(name: "seed", value: seed)
            ]
            return compontents?.url
        }
    }
}


