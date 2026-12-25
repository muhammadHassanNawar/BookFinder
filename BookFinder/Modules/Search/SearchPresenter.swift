//
//  SearchPresenter.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

/// One row of the search results, ready to display.
struct DocumentRow: Hashable {
    let id: String
    let title: String
    let subtitle: String
    let thumbnailURL: URL?
}

enum PagingState: Equatable {
    case idle
    case loading
    case failed(message: String)
}

enum SearchViewState: Equatable {
    case idle
    case loading
    case results([DocumentRow], paging: PagingState)
    case empty(searchText: String)
    case failed(message: String)
}

protocol SearchView: AnyObject {
    func render(_ state: SearchViewState)
    func setSearchText(_ text: String)
    func dismissKeyboard()
}

protocol SearchRouter: AnyObject {
    func showDetails(of document: Document)
}

protocol SearchPresenterProtocol: AnyObject {
    func viewDidLoad()
    func searchTextDidChange(to text: String)
    func didTapSearch(text: String)
    func didTapCancel()
    func didTapRetry()
    func willDisplayRow(at index: Int)
    func didSelectRow(at index: Int)
    func showDocuments(matching query: SearchQuery)
}

final class SearchPresenter {
    weak var view: SearchView?

    /// Shorter text matches too much to be worth searching for while the user is still typing.
    private static let minimumLiveSearchLength = 3
    /// How many rows before the end the next page is requested, so that scrolling doesn't have to stop.
    private static let prefetchDistance = 10

    private let interactor: SearchInteractorProtocol
    private let debouncer: Debouncing
    private weak var router: SearchRouter?

    private var query: SearchQuery?
    private var documents: [Document] = []
    private var rows: [DocumentRow] = []
    private var loadedIDs: Set<Document.ID> = []
    private var nextPage = 1
    private var hasMore = false
    private var paging = PagingState.idle
    private var currentRequest: CancellableRequest?
    /// Changes with every new search, so a late answer to an old search can be recognised and dropped.
    private var searchID = 0

    init(interactor: SearchInteractorProtocol, router: SearchRouter, debouncer: Debouncing) {
        self.interactor = interactor
        self.router = router
        self.debouncer = debouncer
    }

    deinit {
        currentRequest?.cancel()
    }
}

// MARK: - SearchPresenterProtocol
extension SearchPresenter: SearchPresenterProtocol {
    func viewDidLoad() {
        view?.render(.idle)
    }

    func searchTextDidChange(to text: String) {
        debouncer.cancel()
        let text = text.trimmed
        if text.isEmpty {
            reset()
            view?.render(.idle)
        } else if text.count >= Self.minimumLiveSearchLength {
            debouncer.schedule { [weak self] in
                self?.search(for: SearchQuery(text: text, type: .anything))
            }
        }
    }

    func didTapSearch(text: String) {
        let text = text.trimmed
        guard !text.isEmpty else { return }
        view?.dismissKeyboard()
        search(for: SearchQuery(text: text, type: .anything))
    }

    func didTapCancel() {
        reset()
        view?.dismissKeyboard()
        view?.setSearchText("")
        view?.render(.idle)
    }

    func didTapRetry() {
        guard let query = query else { return }
        if documents.isEmpty {
            startSearch(query)
        } else {
            loadNextPage()
        }
    }

    func willDisplayRow(at index: Int) {
        // After a failure the user decides when to try again, so scrolling doesn't repeat a failing request.
        guard index >= rows.count - Self.prefetchDistance, paging == .idle else { return }
        loadNextPage()
    }

    func didSelectRow(at index: Int) {
        guard documents.indices.contains(index) else { return }
        router?.showDetails(of: documents[index])
    }

    func showDocuments(matching query: SearchQuery) {
        view?.setSearchText(query.text)
        startSearch(query)
    }
}

// MARK: - Searching
private extension SearchPresenter {
    /// Starts a search, unless the same one is already running or on screen.
    func search(for query: SearchQuery) {
        debouncer.cancel()
        let hasFailed = documents.isEmpty && currentRequest == nil
        guard query != self.query || hasFailed else { return }
        startSearch(query)
    }

    func startSearch(_ query: SearchQuery) {
        reset()
        self.query = query
        view?.render(.loading)
        load(query)
    }

    /// Stops any waiting or running search and forgets its results.
    func reset() {
        debouncer.cancel()
        currentRequest?.cancel()
        currentRequest = nil
        searchID += 1
        query = nil
        documents = []
        rows = []
        loadedIDs = []
        nextPage = 1
        hasMore = false
        paging = .idle
    }
}

// MARK: - Paging
private extension SearchPresenter {
    func loadNextPage() {
        guard let query = query, hasMore, paging != .loading else { return }
        showResults(paging: .loading)
        load(query)
    }

    func load(_ query: SearchQuery) {
        let id = searchID
        currentRequest = interactor.loadDocuments(matching: query, page: nextPage) { [weak self] result in
            guard let self = self, id == self.searchID else { return }
            self.currentRequest = nil
            switch result {
            case .success(let page): self.didLoad(page, of: query)
            case .failure(let error): self.didFail(with: error)
            }
        }
    }

    func didLoad(_ page: SearchPage, of query: SearchQuery) {
        nextPage += 1
        hasMore = page.hasMore
        // Results can shift between pages while the user scrolls, so the same document may arrive twice.
        let newDocuments = page.documents.filter { loadedIDs.insert($0.id).inserted }
        documents += newDocuments
        rows += newDocuments.map(DocumentRow.init)

        if newDocuments.isEmpty, hasMore {
            load(query)
        } else if documents.isEmpty {
            view?.render(.empty(searchText: query.text))
        } else {
            showResults(paging: .idle)
        }
    }

    func didFail(with error: NetworkError) {
        if documents.isEmpty {
            view?.render(.failed(message: error.userMessage))
        } else {
            showResults(paging: .failed(message: error.userMessage))
        }
    }

    func showResults(paging: PagingState) {
        self.paging = paging
        view?.render(.results(rows, paging: paging))
    }
}

// MARK: - Display text
private extension DocumentRow {
    init(_ document: Document) {
        let authors = document.authorNames?.joined(separator: ", ")
            ?? NSLocalizedString("Unknown author", comment: "")
        id = document.id
        title = document.title ?? NSLocalizedString("Untitled", comment: "")
        subtitle = document.firstPublishYear.map { "\(authors) · \($0)" } ?? authors
        thumbnailURL = document.coverID.flatMap(OpenLibraryAPI.thumbnailURL)
    }
}

private extension NetworkError {
    var userMessage: String {
        switch self {
        case .offline:
            return NSLocalizedString("You appear to be offline. Check your connection and try again.", comment: "")
        case .invalidURL, .badStatus, .invalidResponse, .transport:
            return NSLocalizedString("Couldn't load documents. Please try again.", comment: "")
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
