//
//  SearchInteractor.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

struct SearchPage: Equatable {
    let documents: [Document]
    let hasMore: Bool
}

protocol SearchInteractorProtocol {
    @discardableResult
    func loadDocuments(matching query: SearchQuery,
                       page: Int,
                       completion: @escaping (Result<SearchPage, NetworkError>) -> Void) -> CancellableRequest?
}

final class SearchInteractor: SearchInteractorProtocol {
    private let client: NetworkClientProtocol

    init(client: NetworkClientProtocol) {
        self.client = client
    }

    @discardableResult
    func loadDocuments(matching query: SearchQuery,
                       page: Int,
                       completion: @escaping (Result<SearchPage, NetworkError>) -> Void) -> CancellableRequest? {
        client.load(OpenLibraryAPI.search(query, page: page)) { result in
            completion(result.map { response in
                let requestedSoFar = page * OpenLibraryAPI.pageSize
                return SearchPage(documents: response.docs,
                                  hasMore: !response.docs.isEmpty && requestedSoFar < response.numFound)
            })
        }
    }
}
