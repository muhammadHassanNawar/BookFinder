//
//  DocumentDetailsPresenter.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import Foundation

protocol DocumentDetailsPresenterProtocol: AnyObject {
    func viewDidLoad()
}

class DocumentDetailsPresenter {
    private let view: DocumentDetailsView
    private var document: Document
    private let isbnLimit = 5
    init(view: DocumentDetailsView, document: Document) {
        self.view = view
        self.document = document
    }
}

extension DocumentDetailsPresenter: DocumentDetailsPresenterProtocol {
    func viewDidLoad() {
        view.showTitle(with: document.title!)
        view.showAuthorsNames(with: document.authorName!)
    }
}
