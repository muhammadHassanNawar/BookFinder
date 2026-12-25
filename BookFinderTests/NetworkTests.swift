//
//  NetworkTests.swift
//  BookFinderTests
//

import XCTest
@testable import BookFinder

final class NetworkTests: XCTestCase {
    private let query = SearchQuery(text: "C++ & more", type: .title)

    override func tearDown() {
        StubURLProtocol.handler = nil
        super.tearDown()
    }

    private func load(file: StaticString = #filePath, line: UInt = #line) -> Result<SearchPage, NetworkError>? {
        let interactor = SearchInteractor(client: NetworkClient(session: StubURLProtocol.makeSession()))
        let finished = expectation(description: "finished")
        var received: Result<SearchPage, NetworkError>?
        interactor.loadDocuments(matching: query, page: 1) { result in
            XCTAssertTrue(Thread.isMainThread, file: file, line: line)
            received = result
            finished.fulfill()
        }
        wait(for: [finished], timeout: 5)
        return received
    }

    func testSearchURL() throws {
        let url = try XCTUnwrap(OpenLibraryAPI.search(query, page: 3).url)
        XCTAssertEqual(url.scheme, "https")
        XCTAssertEqual(url.path, "/search.json")
        XCTAssertEqual(url.query, "title=C%2B%2B%20%26%20more&page=3&limit=50&fields=key,title,author_name,isbn,first_publish_year,cover_i")
    }

    func testCoverURLs() {
        XCTAssertEqual(OpenLibraryAPI.coverURL(isbn: "123")?.absoluteString,
                       "https://covers.openlibrary.org/b/isbn/123-L.jpg?default=false")
        XCTAssertEqual(OpenLibraryAPI.thumbnailURL(coverID: 7)?.absoluteString,
                       "https://covers.openlibrary.org/b/id/7-M.jpg?default=false")
    }

    func testDecodesDocumentsWithMissingFields() {
        let json = #"{"numFound":2,"docs":[{"key":"Dune","title":"Dune","author_name":["Frank Herbert"],"isbn":["1"],"first_publish_year":1965,"cover_i":7},{"key":"Bare","title":"Bare"}]}"#
        StubURLProtocol.handler = { _ in (200, Data(json.utf8)) }
        let documents: [Document] = [
            .stub("Dune", authors: ["Frank Herbert"], isbns: ["1"], year: 1965, coverID: 7),
            .stub("Bare")
        ]
        XCTAssertEqual(load(), .success(SearchPage(documents: documents, hasMore: false)))
    }

    func testHasMoreUntilEveryMatchWasRequested() throws {
        let pageSize = OpenLibraryAPI.pageSize
        let docs = #"[{"key":"A"}]"#
        StubURLProtocol.handler = { _ in (200, Data("{\"numFound\":\(pageSize + 1),\"docs\":\(docs)}".utf8)) }
        XCTAssertTrue(try XCTUnwrap(load()).get().hasMore)
        StubURLProtocol.handler = { _ in (200, Data("{\"numFound\":\(pageSize),\"docs\":\(docs)}".utf8)) }
        XCTAssertFalse(try XCTUnwrap(load()).get().hasMore)
    }

    func testFailuresAreReported() {
        StubURLProtocol.handler = { _ in (503, Data()) }
        XCTAssertEqual(load(), .failure(.badStatus(503)))
        StubURLProtocol.handler = { _ in (200, Data("oops".utf8)) }
        XCTAssertEqual(load(), .failure(.invalidResponse))
        StubURLProtocol.handler = { _ in throw URLError(.notConnectedToInternet) }
        XCTAssertEqual(load(), .failure(.offline))
    }
}
