//
//  Extension.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

extension String: @retroactive Identifiable {
    public var id: String { self }
}
