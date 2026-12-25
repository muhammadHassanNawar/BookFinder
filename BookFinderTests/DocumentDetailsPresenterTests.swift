//
//  DocumentDetailsPresenterTests.swift
//  BookFinderTests
//
//  Created by Mohamed Hassan Nawar on 27/06/2021.
//

import XCTest
@testable import BookFinder

final class DocumentDetailsPresenterTests: XCTestCase {
    private final class ViewSpy: DocumentDetailsView {
        private(set) var sections: [DocumentDetailsSection]?
        func show(sections: [DocumentDetailsSection]) { self.sections = sections }
    }

    private final class RouterSpy: DocumentDetailsRouter {
        private(set) var queries: [SearchQuery] = []
        func showRelatedDocuments(for query: SearchQuery) { queries.append(query) }
    }

    private func sections(for document: Document) -> [DocumentDetailsSection]? {
        let view = ViewSpy()
        let presenter = DocumentDetailsPresenter(document: document, router: RouterSpy())
        presenter.view = view
        presenter.viewDidLoad()
        return view.sections
    }

    func testShowsTitleAuthorsAndFirstFiveCovers() {
        let isbns = (1...7).map(String.init)
        let sections = self.sections(for: .stub("Dune", authors: ["Frank Herbert"], isbns: isbns))
        let covers = isbns.prefix(5).map { DocumentCover(isbn: $0, imageURL: OpenLibraryAPI.coverURL(isbn: $0)) }
        XCTAssertEqual(sections, [.title("Dune"), .authors(["Frank Herbert"]), .covers(covers)])
    }

    func testMissingInformationHasNoSection() {
        XCTAssertEqual(sections(for: .stub("Dune", isbns: [])), [.title("Dune")])
        XCTAssertEqual(sections(for: .stub(nil)), [])
    }

    func testSelectionsAskForRelatedDocuments() {
        let router = RouterSpy()
        let presenter = DocumentDetailsPresenter(document: .stub("Dune"), router: router)
        presenter.didSelectTitle("Dune")
        presenter.didSelectAuthor("Frank Herbert")
        XCTAssertEqual(router.queries, [SearchQuery(text: "Dune", type: .title),
                                          SearchQuery(text: "Frank Herbert", type: .author)])
    }
}
