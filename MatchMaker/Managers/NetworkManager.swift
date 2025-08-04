//
//  NetworkManager.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//

import Foundation
import Combine

class NetworkManager {
    static let shared = NetworkManager()
    
    private init() {}
    
    private var cancellables = Set<AnyCancellable>()
    
    ///generic func to fetch data
    func getData<T: Decodable>(from endPoint: EndPoint, type: T.Type) -> Future<T, Error> {
        return Future<T, Error> { [weak self] promise in
            ///Ensure self exists and URL is valid
            guard let self = self, let url = endPoint.url else {
                return promise(.failure(NetworkError.invalidURL)) ///give error if invalid url
            }
            
            URLSession.shared.dataTaskPublisher(for: url)
                .tryMap { (data, response) -> Data in
                    guard let httpResponse = response as? HTTPURLResponse, 200...299 ~= httpResponse.statusCode else {
                        throw NetworkError.responseError ///give error if receive unexpected status code
                    }
                    return data
                }
                .decode(type: T.self, decoder: JSONDecoder()) ///decode
                .receive(on: RunLoop.main) ///ui ipdate on main thread
                .sink(receiveCompletion: { (completion) in
                    if case let .failure(error) = completion {
                        switch error {
                        case let decodingError as DecodingError:
                            promise(.failure(decodingError))
                        case let apiError as NetworkError:
                            promise(.failure(apiError))
                        default:
                            promise(.failure(NetworkError.unknown))
                        }
                    }
                }, receiveValue: { promise(.success($0)) }) /// Pass  value to the caller
                .store(in: &self.cancellables) ///Store subscription to keep ongoing
        }
    }
    
    ///dowloading image data
    func downloadImageData(from url: URL) async throws -> Data {
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw NetworkError.responseError ///give error if receive unexpected status code
        }
        
        return data
    }
}
