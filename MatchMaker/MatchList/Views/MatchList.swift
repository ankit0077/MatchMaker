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
                if viewModel.profileList.isEmpty && !viewModel.isLoading {
                    /// Show when there’s no data and not loading
                    VStack(spacing: 10) {
                        Image(systemName: "person.crop.circle.badge.exclamationmark")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.gray)
                        
                        Text("No profiles available")
                            .font(.headline)
                            .foregroundColor(.gray)
                    }
                }else {
                    ScrollView {
                        LazyVStack {
                            ForEach(viewModel.profileList) { profile in
                                profileCard(for: profile)///profile card
                            }
                        }
                    }
                }
                
                ///Show loading spinner
                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .navigationTitle("Profiles") ///page title
            .navigationBarTitleDisplayMode(.inline) ///title style
            .alert(item: $viewModel.errorMessage) { message in
                Alert(title: Text("Error"), message: Text(message), dismissButton: .default(Text("OK")))
            }///alert to show error
        }.onAppear {
            if viewModel.profileList.isEmpty {
                viewModel.getMatchList()///load initial list
            }
        }
    }
    
    @ViewBuilder
    private func profileCard(for profile: ProfileUserData) -> some View {
        ProfileCardView(
            profile: profile,
            ///accept action
            onAccept: {
                if ((profile.id?.value != nil) && (profile.id?.value != "")) { ///check if profile is not empty or nil
                    withAnimation(.easeIn(duration: 0.5)) {
                        ///update status accepted
                        viewModel.updateProfile(profile, isAccepted: true)
                    }
                } else {
                    viewModel.errorMessage = "Id is nil can't Accept \(profile.name?.title ?? "") \(profile.name?.first ?? "") \(profile.name?.last ?? "") profile. Please check with administrator."
                }
            },
            ///reject action
            onReject: {
                if ((profile.id?.value != nil) && (profile.id?.value != "")) { ///check if profile is not empty or nil
                    withAnimation(.easeIn(duration: 0.5)) {
                        ///update status rejected
                        viewModel.updateProfile(profile, isRejected: true)
                    }
                }else {
                    viewModel.errorMessage = "Id is nil can't Reject \(profile.name?.title ?? "") \(profile.name?.first ?? "") \(profile.name?.last ?? "") profile. Please check with administrator."
                }
            }
        )
        .onAppear {
            if profile == viewModel.profileList.last { ///check if last cell is arrived on screen
                viewModel.getMatchList(isNextPage: true) ///calling more data on next page in pagination
            }
        }
    }
}

#Preview {
    MatchList()
}
