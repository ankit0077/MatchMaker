//
//  MatchListViewModel.swift
//  MatchMaker
//
//  Created by Ankit Ashok Shelar on 02/08/25.
//
import Combine

class MatchListViewModel : ObservableObject {
    
    private var cancellables = Set<AnyCancellable>()
    @Published var profileList : [ProfileUserData] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    private var currentPage = 1
    private var isLastPage = false
    
    func getMatchList(isNextPage: Bool = false) {
        isLoading = true
        errorMessage = nil
        
        NetworkManager.shared.getData(page: currentPage, type: ProfileUserDataList.self)
            .sink { [weak self] completion in
                self?.isLoading = false
                switch completion {
                case .finished:
                    print("Finished")
                case .failure(let err):
                    self?.errorMessage = err.localizedDescription
                }
            } receiveValue: { [weak self] dataList in
                guard let self = self else { return }
                
                if dataList.results.isEmpty {
                    self.isLastPage = true
                } else {
                    self.currentPage += 1
                    if isNextPage {
                        self.profileList.append(contentsOf: dataList.results)
                    } else {
                        self.profileList = dataList.results
                    }
                }
            }.store(in: &cancellables)
    }
}
