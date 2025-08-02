//
//  LoadingView.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import SwiftUI

struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .edgesIgnoringSafeArea(.all)

            ProgressView("Loading...")
                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                .padding()
                .background(Color.gray.opacity(0.8))
                .cornerRadius(12)
                .foregroundColor(.white)
        }
    }
}
