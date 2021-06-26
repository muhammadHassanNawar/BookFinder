//
//  SearchPresenter.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import Foundation

class SearchPresenter {
    private let view: SearchView
    private let interactor: SearchInteractor?
    
    init(view: SearchView, interactor: SearchInteractor?) {
        self.view = view
        self.interactor = interactor
    }
}
