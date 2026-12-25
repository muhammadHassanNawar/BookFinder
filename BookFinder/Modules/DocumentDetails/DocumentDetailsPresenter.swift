//
//  DocumentDetailsPresenter.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import Foundation

enum DocumentDetailsSection: Equatable {
    case title(String)
    case authors([String])
    case covers([DocumentCover])
}

struct DocumentCover: Equatable {
    let isbn: String
    let imageURL: URL?
}

protocol DocumentDetailsView: AnyObject {
    func show(sections: [DocumentDetailsSection])
}

protocol DocumentDetailsRouter: AnyObject {
    func showRelatedDocuments(for query: SearchQuery)
}

protocol DocumentDetailsPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didSelectTitle(_ title: String)
    func didSelectAuthor(_ author: String)
}

final class DocumentDetailsPresenter {
    weak var view: DocumentDetailsView?

    private static let maximumCovers = 5
    private let document: Document
    private weak var router: DocumentDetailsRouter?

    init(document: Document, router: DocumentDetailsRouter) {
        self.document = document
        self.router = router
    }

    /// Only the sections that have something to show.
    private func makeSections() -> [DocumentDetailsSection] {
        var sections: [DocumentDetailsSection] = []
        if let title = document.title, !title.isEmpty {
            sections.append(.title(title))
        }
        if let authors = document.authorNames, !authors.isEmpty {
            sections.append(.authors(authors))
        }
        if let isbns = document.isbns, !isbns.isEmpty {
            sections.append(.covers(isbns.prefix(Self.maximumCovers).map {
                DocumentCover(isbn: $0, imageURL: OpenLibraryAPI.coverURL(isbn: $0))
            }))
        }
        return sections
    }
}

// MARK: - DocumentDetailsPresenterProtocol
extension DocumentDetailsPresenter: DocumentDetailsPresenterProtocol {
    func viewDidLoad() {
        view?.show(sections: makeSections())
    }

    func didSelectTitle(_ title: String) {
        router?.showRelatedDocuments(for: SearchQuery(text: title, type: .title))
    }

    func didSelectAuthor(_ author: String) {
        router?.showRelatedDocuments(for: SearchQuery(text: author, type: .author))
    }
}
