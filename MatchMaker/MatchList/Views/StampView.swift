//
//  Ribbion.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import SwiftUI

struct StampView: View {
    var text: String
    var color: Color

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 32, weight: .black))
            .foregroundColor(color)
            .padding(10)
            .overlay(
                RoundedRectangle(cornerRadius: 5)
                    .stroke(color, lineWidth: 3)
            )
            .rotationEffect(.degrees(-15))
            .shadow(color: color.opacity(0.3), radius: 4, x: 4, y: 4)
            .opacity(0.85)
    }
}


#Preview {
    StampView(text: "Test", color: .red)
}
