//
//  ImageFileManager.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 03/08/25.
//

import Foundation
import UIKit

class ImageFileManager {
    static let shared = ImageFileManager()
    
    private init() {}
    
    ///Directory to save images (Documents folder)
    private var directoryURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    ///Save image data to file with given name
    func saveImage(_ data: Data, with name: String) throws {
        let url = directoryURL.appendingPathComponent(name)
        try data.write(to: url)
    }
    
    ///Load image from file if it exists
    func loadImage(named name: String) -> UIImage? {
        let url = directoryURL.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }
    
    ///Check if image file already exists
    func imageExists(name filename: String) -> Bool {
        let url = directoryURL.appendingPathComponent(filename)
        return FileManager.default.fileExists(atPath: url.path)
    }
    
    ///Convert image URL to Data and save if not already saved
    func saveProfileImage(profile: ProfileUserData) async {
        guard let urlString = profile.picture?.large,
              let url = URL(string: urlString)
        else { return }
        
        let filename = url.lastPathComponent
        
        guard !imageExists(name: filename) else {
            print("File already exists, skipping saving file")
            return
        }
        
        do {
            let imageData = try await NetworkManager.shared.downloadImageData(from: url)
            try ImageFileManager.shared.saveImage(imageData, with: filename)
        }catch {
            print("Failed to save image to file system : \(error)")
        }
    }
}
