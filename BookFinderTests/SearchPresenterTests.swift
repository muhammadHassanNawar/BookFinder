//
//  SearchPresenterTests.swift
//  BookFinderTests
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import XCTest
@testable import BookFinder

final class SearchPresenterTests: XCTestCase {
    private var interactor: InteractorSpy!
    private var view: SearchViewSpy!
    private var router: SearchRouterSpy!
    private var debouncer: ManualDebouncer!
    private var presenter: SearchPresenter!

    override func setUp() {
        super.setUp()
        interactor = InteractorSpy()
        view = SearchViewSpy()
        router = SearchRouterSpy()
        debouncer = ManualDebouncer()
        presenter = SearchPresenter(interactor: interactor, router: router, debouncer: debouncer)
        presenter.view = view
    }

    override func tearDown() {
        presenter = nil
        view = nil
        router = nil
        debouncer = nil
        interactor = nil
        super.tearDown()
    }

    private func answer(_ index: Int, with titles: [String], hasMore: Bool = false) {
        interactor.calls[index].complete(.success(SearchPage(documents: titles.map { Document.stub($0) }, hasMore: hasMore)))
    }

    func testSearchShowsLoadingThenResults() {
        presenter.didTapSearch(text: "  dune ")
        answer(0, with: ["Dune"])

        XCTAssertEqual(interactor.calls[0].query, SearchQuery(text: "dune", type: .anything))
        XCTAssertEqual(interactor.calls[0].page, 1)
        XCTAssertEqual(view.states, [.loading, .results([.stub("Dune")], paging: .idle)])
        XCTAssertEqual(view.keyboardDismissals, 1)
    }

    func testRowsAreReadyToDisplay() {
        let document = Document.stub("Good Omens", authors: ["Terry Pratchett", "Neil Gaiman"], year: 1990, coverID: 7)
        presenter.didTapSearch(text: "omens")
        interactor.calls[0].complete(.success(SearchPage(documents: [document], hasMore: false)))

        let row = DocumentRow(id: "Good Omens", title: "Good Omens", subtitle: "Terry Pratchett, Neil Gaiman · 1990",
                              thumbnailURL: OpenLibraryAPI.thumbnailURL(coverID: 7))
        XCTAssertEqual(view.states.last, .results([row], paging: .idle))
    }

    func testBlankSearchIsIgnored() {
        presenter.didTapSearch(text: "   ")
        XCTAssertTrue(interactor.calls.isEmpty)
        XCTAssertTrue(view.states.isEmpty)
    }

    func testNoResultsShowsEmptyState() {
        presenter.didTapSearch(text: "zzz")
        answer(0, with: [])
        XCTAssertEqual(view.states.last, .empty(searchText: "zzz"))
    }

    func testReachingEndAppendsNextPage() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: ["A"], hasMore: true)
        presenter.willDisplayRow(at: 0)
        presenter.willDisplayRow(at: 0)
        XCTAssertEqual(interactor.calls.map(\.page), [1, 2], "a page must only be requested once")
        XCTAssertEqual(view.states.last, .results([.stub("A")], paging: .loading))

        answer(1, with: ["B"])
        XCTAssertEqual(view.states.last, .results([.stub("A"), .stub("B")], paging: .idle))
        presenter.willDisplayRow(at: 0)
        XCTAssertEqual(interactor.calls.count, 2, "nothing to load after the last page")
    }

    func testNewSearchStartsPagingAgain() {
        presenter.didTapSearch(text: "first")
        answer(0, with: ["A"], hasMore: true)
        presenter.willDisplayRow(at: 0)
        answer(1, with: ["B"], hasMore: false)

        presenter.didTapSearch(text: "second")
        answer(2, with: ["C"], hasMore: true)
        presenter.willDisplayRow(at: 0)

        XCTAssertEqual(interactor.calls.map(\.page), [1, 2, 1, 2])
        XCTAssertEqual(interactor.calls[3].query.text, "second")
    }

    func testNewSearchCancelsRunningOneAndDropsItsLateAnswer() {
        presenter.didTapSearch(text: "old")
        presenter.didTapSearch(text: "new")
        XCTAssertTrue(interactor.calls[0].request.isCancelled)

        answer(0, with: ["Old"])
        XCTAssertEqual(view.states, [.loading, .loading])
        answer(1, with: ["New"])
        XCTAssertEqual(view.states.last, .results([.stub("New")], paging: .idle))
    }

    func testTypedSearchAfterRelatedSearchMatchesAnything() {
        presenter.showDocuments(matching: SearchQuery(text: "Frank Herbert", type: .author))
        XCTAssertEqual(view.searchText, "Frank Herbert")
        answer(0, with: ["Dune"])
        presenter.didTapSearch(text: "swift")
        XCTAssertEqual(interactor.calls.map(\.query.type), [.author, .anything])
    }

    func testFirstPageFailureCanBeRetried() {
        presenter.didTapSearch(text: "dune")
        interactor.calls[0].complete(.failure(.offline))
        guard case .failed = view.states.last else { return XCTFail("expected the failed state") }

        presenter.didTapRetry()
        XCTAssertEqual(interactor.calls[1].query, interactor.calls[0].query)
    }

    func testLaterPageFailureKeepsResultsAndWaitsForRetry() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: ["A"], hasMore: true)
        presenter.willDisplayRow(at: 0)
        interactor.calls[1].complete(.failure(.transport))

        guard case .results([.stub("A")], .failed) = view.states.last else { return XCTFail("expected results") }
        presenter.willDisplayRow(at: 0)
        XCTAssertEqual(interactor.calls.count, 2, "scrolling must not repeat a failing request")
        presenter.didTapRetry()
        XCTAssertEqual(interactor.calls.map(\.page), [1, 2, 2])
    }

    func testNextPageIsRequestedShortlyBeforeTheEnd() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: (0..<50).map(String.init), hasMore: true)
        presenter.willDisplayRow(at: 39)
        XCTAssertEqual(interactor.calls.count, 1)
        presenter.willDisplayRow(at: 40)
        XCTAssertEqual(interactor.calls.count, 2)
    }

    func testDocumentRepeatedAcrossPagesIsShownOnce() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: ["A", "B"], hasMore: true)
        presenter.willDisplayRow(at: 1)
        answer(1, with: ["B", "C"])
        XCTAssertEqual(view.states.last, .results([.stub("A"), .stub("B"), .stub("C")], paging: .idle))
    }

    func testPageWithNothingNewLoadsTheOneAfter() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: ["A"], hasMore: true)
        presenter.willDisplayRow(at: 0)
        answer(1, with: ["A"], hasMore: true)
        XCTAssertEqual(interactor.calls.map(\.page), [1, 2, 3])
    }

    func testTypingSearchesOnceAfterAPause() {
        ["dun", "dune", "dune "].forEach(presenter.searchTextDidChange)
        XCTAssertTrue(interactor.calls.isEmpty)
        debouncer.fire()
        XCTAssertEqual(interactor.calls.map(\.query.text), ["dune"])
    }

    func testShortTextIsOnlySearchedOnRequest() {
        presenter.searchTextDidChange(to: "it")
        debouncer.fire()
        XCTAssertTrue(interactor.calls.isEmpty)
        presenter.didTapSearch(text: "it")
        XCTAssertEqual(interactor.calls.count, 1)
    }

    func testTappingSearchDoesNotRepeatTheLiveSearch() {
        presenter.searchTextDidChange(to: "dune")
        presenter.didTapSearch(text: "dune")
        debouncer.fire()
        presenter.didTapSearch(text: "dune")
        XCTAssertEqual(interactor.calls.count, 1)
    }

    func testClearingTheTextClearsTheResults() {
        presenter.didTapSearch(text: "dune")
        presenter.searchTextDidChange(to: "")
        XCTAssertTrue(interactor.calls[0].request.isCancelled)
        XCTAssertEqual(view.states.last, .idle)
    }

    func testCancelClearsEverything() {
        presenter.didTapSearch(text: "dune")
        presenter.didTapCancel()
        XCTAssertTrue(interactor.calls[0].request.isCancelled)
        XCTAssertEqual(view.searchText, "")
        XCTAssertEqual(view.states.last, .idle)
        answer(0, with: ["Late"])
        XCTAssertEqual(view.states.last, .idle)
    }

    func testSelectingDocumentShowsItsDetails() {
        presenter.didTapSearch(text: "dune")
        answer(0, with: ["A", "B"])
        presenter.didSelectRow(at: 1)
        presenter.didSelectRow(at: 9)
        XCTAssertEqual(router.shownDocuments, [.stub("B")])
    }

    func testPresenterDoesNotKeepItsViewAlive() {
        weak var weakView = view
        view = nil
        XCTAssertNil(weakView)
    }
}
