//
//  MatchRow.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct ProfileCardView: View {
    var profile: ProfileUserData
    var onAccept: (() -> Void)? = nil
    var onReject: (() -> Void)? = nil
    
    var body: some View {
        ZStack {
            ///Background image
            profileImageView(profile.picture?.large ?? "")
            
            ///Centered Stamp Overlay
            if (profile.isAccepted ?? false) {
                StampView(text: "Accepted", color: .green)
                    .transition(.scale.combined(with: .opacity))
            } else if (profile.isRejected ?? false) {
                StampView(text: "Rejected", color: .red)
                    .transition(.scale.combined(with: .opacity))
            }
            
            ///Bottom overlays: gradient + buttons + info
            VStack() {
                Spacer()
                
                ZStack(alignment: .bottom) {
                    ///Gradient overlay
                    LinearGradient(
                        gradient: Gradient(colors: [Color.black.opacity(0.0), Color.black.opacity(1)]), startPoint: .center, endPoint: .bottom
                    )
                    .cornerRadius(20)
                    .frame(height: 300)
                    .frame(maxWidth: .infinity)
                    
                    ///Info + Actions buttons
                    VStack(spacing: 16) {
                        ///Actions Buttons
                        if !(profile.isAccepted ?? false) && !(profile.isRejected ?? false) {
                            HStack(spacing: 20) {
                                Button {
                                    print("rejected")
                                    onReject?()
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Circle().fill(Color.pink))
                                }

                                
                                Button {
                                    print("Accepted")
                                    onAccept?()
                                } label: {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 28, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding()
                                        .background(Circle().fill(Color.green))
                                }
                            }
                        }
                        
                        ///Info
                        HStack(alignment: .top, spacing: 6) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 8, height: 8)
                                .padding(.top, 6)
                            VStack(alignment: .leading, spacing: 4) {
                                Text("\(profile.name?.title ?? "--"). \(profile.name?.first ?? "--") \(profile.name?.last ?? "--")")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                
                                infoView(icon: "calendar.circle.fill", text: "\(profile.dob?.age ?? 0)")
                                infoView(icon: "person.2.fill", text: profile.gender ?? "--")
                                infoView(icon: "location.fill", text: "\(profile.location?.street?.number ?? 0) \(profile.location?.street?.name ?? "--"), \(profile.location?.city ?? "--"), \(profile.location?.state ?? "--"), \(profile.location?.country ?? "--")")
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 20)
                    .frame(maxWidth: .infinity)
                }
                }
        }
        .frame(width: 350, height: 500)
        .shadow(radius: 10)
        .padding(.vertical, 10)
    }
    
    @ViewBuilder
    func infoView(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(.white)
                .font(.caption)
            Text(text)
                .foregroundColor(.white)
                .font(.caption)
        }
    }
    
    @ViewBuilder
    func profileImageView(_ urlString: String?, width: CGFloat = 350, height: CGFloat = 500) -> some View {
        let defaultImageView = Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(width: width, height: height)
            .overlay(
                Image(systemName: "person.crop.rectangle")
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.white.opacity(0.7))
                    .padding(40)
            )
            .cornerRadius(20)
        
        if let urlString = urlString, let url = URL(string: urlString) {
            let imageName = url.lastPathComponent
            
            if let localImage = ImageFileManager.shared.loadImage(named: imageName) {
                ///show local image
                Image(uiImage: localImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: height)
                    .clipped()
                    .cornerRadius(20)
            } else {
                ///if image not available locally fetch from internet
                WebImage(url: url)
                    .resizable()
                    .indicator(.activity)
                    .aspectRatio(contentMode: .fill)
                    .frame(width: width, height: height)
                    .clipped()
                    .cornerRadius(20)
            }
        } else {
            ///Invalid url show placeholder
            defaultImageView
        }
    }
}



#Preview {
    ProfileCardView(profile: ProfileUserData(gender: "female", name: NameData(title: "Ms", first: "Test", last: "Test"), id: nil, picture: PictureData(large: "https://randomuser.me/api/portraits/women/23.jpg"), location: LocationData(street: StreetData(number: 8054, name: "Coastal Highway"), city: "Vanier", state: "Nova Scotia", country: "Canada"), dob: DobData(age: 26)))
}
