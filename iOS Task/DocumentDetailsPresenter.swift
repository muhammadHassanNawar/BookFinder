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
        showDocumentTitle()
        showDocumentAuthors()
        showDocumentIsbns()
    }
    
    func showDocumentTitle() {
        if let title = document.title {
            view.getDocumentTitle(with: title)
        }
    }
    
    func showDocumentAuthors() {
        if let authorName = document.authorName {
            view.getDocumentAuthorsNames(with: authorName)
        }
    }
    
    func showDocumentIsbns() {
        guard let isbns = getFirstFiveIsbns()  else {return }
        self.view.getDocumentIsbnsList(with: isbns)
    }
    
    func getFirstFiveIsbns() -> [String]? {
        return document.isbn?.takeElements(elementCount: isbnLimit)
    }
}
