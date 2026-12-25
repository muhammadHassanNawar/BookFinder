//
//  AppCoordinator.swift
//  BookFinder
//

import UIKit

/// Builds each screen and moves between them, so that no screen knows about another.
final class AppCoordinator {
    private static let searchDelay: TimeInterval = 0.5

    private let navigationController: UINavigationController
    private let networkClient: NetworkClientProtocol
    private let imageLoader: ImageLoading
    private weak var searchPresenter: SearchPresenterProtocol?

    init(navigationController: UINavigationController,
         networkClient: NetworkClientProtocol = NetworkClient(),
         imageLoader: ImageLoading = ImageLoader()) {
        self.navigationController = navigationController
        self.networkClient = networkClient
        self.imageLoader = imageLoader
    }

    func start() {
        let presenter = SearchPresenter(interactor: SearchInteractor(client: networkClient),
                                        router: self,
                                        debouncer: Debouncer(delay: Self.searchDelay))
        let viewController = SearchViewController(presenter: presenter, imageLoader: imageLoader)
        presenter.view = viewController
        searchPresenter = presenter
        navigationController.setViewControllers([viewController], animated: false)
    }
}

// MARK: - SearchRouter
extension AppCoordinator: SearchRouter {
    func showDetails(of document: Document) {
        let presenter = DocumentDetailsPresenter(document: document, router: self)
        let viewController = DocumentDetailsViewController(presenter: presenter, imageLoader: imageLoader)
        presenter.view = viewController
        navigationController.pushViewController(viewController, animated: true)
    }
}

// MARK: - DocumentDetailsRouter
extension AppCoordinator: DocumentDetailsRouter {
    func showRelatedDocuments(for query: SearchQuery) {
        navigationController.popToRootViewController(animated: true)
        searchPresenter?.showDocuments(matching: query)
    }
}
