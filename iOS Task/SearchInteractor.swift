//
//  SearchInteractor.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

protocol SearchInteractorProtocol {
    func loadDocuments(searchType: SearchType, page: Int, searchText: String, completionHundler: @escaping (SearchResult?, String?) -> Void)
}

class SearchInteractor {
    private let limit = 100
    private var coreNetwork: CoreNetworkProtocol
    
    init(coreNetwork: CoreNetworkProtocol) {
        self.coreNetwork = coreNetwork
    }
}

extension SearchInteractor: SearchInteractorProtocol {
    func loadDocuments(searchType: SearchType, page: Int, searchText: String, completionHundler: @escaping (SearchResult?, String?) -> Void) {
        let parameter = [searchType.identifier: searchText, "page": page, "limit": limit] as [String: AnyObject]
        let request = RequestSpecs<SearchResult>(method: .GET, urlString: "search.json", parameters: parameter)
        coreNetwork.makeRequest(request: request, completion: { model, error in
            completionHundler(model, error?.localizedDescription)
        })
    }
}
