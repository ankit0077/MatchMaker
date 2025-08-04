#MatchMate

**MatchMate** is a Swift-based iOS app that fetches random user profiles, allows the user to accept or reject profiles, and persists all relevant data using **Core Data**. It supports offline usage and automatically merges local changes when the internet becomes available again.

#Tech Stack

- **Swift**
- **SwiftUI**
- **Combine**
- **Core Data**
- **SDWebImageSwiftUI** (via CocoaPods) – for efficient image loading and caching


#Installation

1. Clone the repository:
   git clone https://github.com/your-username/MatchMate.git
   cd MatchMate

2. Install CocoaPods dependencies:
   pod install

3. Open the workspace:
   open MatchMate.xcworkspace

---

#Features

- Fetches user profiles from [randomuser.me](https://randomuser.me)
- Saves profiles to **Core Data**
- Saves profile images locally to the device's file system
- Merges new data with local profiles while preserving status (accepted/rejected)
- Offline support: 
  - Shows saved profiles even without internet
  - Accept/reject actions are saved locally and merged with fresh data later
- MVVM architecture with Combine for data flow

---

#Offline Handling

- When offline:
  - The app loads profiles from Core Data
  - Accept/reject actions are persisted locally
- When back online:
  - The app fetches fresh profiles from the API
  - Merges online profiles with local ones while retaining local interaction status

---

#Image Handling

- Images are downloaded using `SDWebImageSwiftUI`
- Once downloaded, images are saved to the local file system
- If offline, the app displays the locally cached image (if available)

---

#Dependencies

- [SDWebImageSwiftUI](https://github.com/SDWebImage/SDWebImageSwiftUI)
