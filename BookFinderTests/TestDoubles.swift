//
//  TestDoubles.swift
//  BookFinderTests
//

import Foundation
@testable import BookFinder

final class RequestSpy: CancellableRequest {
    private(set) var isCancelled = false
    func cancel() { isCancelled = true }
}

/// Records each request so a test can answer it when it chooses.
final class InteractorSpy: SearchInteractorProtocol {
    struct Call {
        let query: SearchQuery
        let page: Int
        let request: RequestSpy
        let complete: (Result<SearchPage, NetworkError>) -> Void
    }

    private(set) var calls: [Call] = []

    func loadDocuments(matching query: SearchQuery,
                       page: Int,
                       completion: @escaping (Result<SearchPage, NetworkError>) -> Void) -> CancellableRequest? {
        let request = RequestSpy()
        calls.append(Call(query: query, page: page, request: request, complete: completion))
        return request
    }
}

final class SearchViewSpy: SearchView {
    private(set) var states: [SearchViewState] = []
    private(set) var searchText: String?
    private(set) var keyboardDismissals = 0

    func render(_ state: SearchViewState) { states.append(state) }
    func setSearchText(_ text: String) { searchText = text }
    func dismissKeyboard() { keyboardDismissals += 1 }
}

/// Holds the scheduled action until a test decides that the wait is over.
final class ManualDebouncer: Debouncing {
    private var action: (() -> Void)?
    func schedule(_ action: @escaping () -> Void) { self.action = action }
    func cancel() { action = nil }
    func fire() {
        let action = self.action
        self.action = nil
        action?()
    }
}

final class SearchRouterSpy: SearchRouter {
    private(set) var shownDocuments: [Document] = []
    func showDetails(of document: Document) { shownDocuments.append(document) }
}

/// Answers every request made through its session with a canned response.
final class StubURLProtocol: URLProtocol {
    static var handler: ((URLRequest) throws -> (Int, Data))?

    static func makeSession() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [StubURLProtocol.self]
        return URLSession(configuration: configuration)
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        do {
            guard let handler = Self.handler, let url = request.url else { throw URLError(.unknown) }
            let (status, data) = try handler(request)
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
}

extension DocumentRow {
    static func stub(_ title: String) -> DocumentRow {
        DocumentRow(id: title, title: title, subtitle: "Unknown author", thumbnailURL: nil)
    }
}

extension Document {
    static func stub(_ title: String?, authors: [String]? = nil, isbns: [String]? = nil,
                     year: Int? = nil, coverID: Int? = nil) -> Document {
        Document(id: title ?? "", title: title, authorNames: authors, isbns: isbns,
                 firstPublishYear: year, coverID: coverID)
    }
}
