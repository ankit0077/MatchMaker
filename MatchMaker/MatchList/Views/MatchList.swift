//
//  ContentView.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import SwiftUI

struct MatchList: View {
    
    @ObservedObject var viewModel = MatchListViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                ScrollView {
                    LazyVStack {
                        ForEach(viewModel.profileList) { profile in
                            profileCard(for: profile)
                        }
                    }
                }
                
                // Show loading spinner
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .navigationTitle("Profiles")
            .navigationBarTitleDisplayMode(.inline)
            .alert(isPresented: Binding<Bool>(
                get: {viewModel.errorMessage != nil },
                set: {_ in viewModel.errorMessage = nil}
            )) {
                Alert(
                    title: Text("Error"),
                    message: Text(viewModel.errorMessage ?? "Unknown error"),
                    dismissButton: .default(Text("OK"))
                )
            }
        }.onAppear {
            if viewModel.profileList.isEmpty {
                viewModel.getMatchList()
            }
        }
    }
    
    @ViewBuilder
    private func profileCard(for profile: ProfileUserData) -> some View {
        ProfileCardView(
            profile: profile,
            onAccept: {
                if let index = viewModel.profileList.firstIndex(of: profile) {
                    withAnimation(.easeIn(duration: 0.5)) {
                        viewModel.profileList[index].isAccepted = true
                    }
                    
                }
            },
            onReject: {
                if let index = viewModel.profileList.firstIndex(of: profile) {
                    withAnimation(.easeIn(duration: 0.5)) {
                        viewModel.profileList[index].isRejected = true
                    }
                }
            }
        )
        .onAppear {
            if profile == viewModel.profileList.last {
                viewModel.getMatchList(isNextPage: true)
            }
        }
    }
}

#Preview {
    MatchList()
}
