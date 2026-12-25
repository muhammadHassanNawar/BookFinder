//
//  SearchViewController.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import UIKit

final class SearchViewController: UIViewController {
    private enum Section {
        case results
    }

    private let presenter: SearchPresenterProtocol
    private let imageLoader: ImageLoading

    @IBOutlet private weak var loadingView: UIActivityIndicatorView!
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!

    private let placeholderView = PlaceholderView()
    private let pagingFooterView = PagingFooterView()
    private lazy var dataSource = makeDataSource()

    init(presenter: SearchPresenterProtocol, imageLoader: ImageLoading) {
        self.presenter = presenter
        self.imageLoader = imageLoader
        super.init(nibName: String(describing: SearchViewController.self), bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = NSLocalizedString("Documents", comment: "")
        setupSearchBar()
        setupTableView()
        presenter.viewDidLoad()
    }
}

// MARK: - SearchView
extension SearchViewController: SearchView {
    func render(_ state: SearchViewState) {
        placeholderView.isHidden = true
        loadingView.stopAnimating()

        switch state {
        case .idle:
            show(rows: [])
            placeholderView.show(message: NSLocalizedString("Search for a book, a title or an author.", comment: ""))
        case .loading:
            show(rows: [])
            loadingView.startAnimating()
        case .results(let rows, let paging):
            show(rows: rows, paging: paging)
        case .empty(let searchText):
            show(rows: [])
            let format = NSLocalizedString("No documents found for “%@”.", comment: "")
            placeholderView.show(message: String(format: format, searchText))
        case .failed(let message):
            show(rows: [])
            placeholderView.show(message: message, canRetry: true)
        }
    }

    func setSearchText(_ text: String) {
        searchBar.text = text
    }

    func dismissKeyboard() {
        searchBar.resignFirstResponder()
    }
}

// MARK: - UISearchBarDelegate
extension SearchViewController: UISearchBarDelegate {
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: true)
    }

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        presenter.searchTextDidChange(to: searchText)
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        presenter.didTapSearch(text: searchBar.text ?? "")
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        presenter.didTapCancel()
    }
}

// MARK: - UITableViewDelegate
extension SearchViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        // The presenter may update the table, which isn't allowed while it is laying out its cells.
        DispatchQueue.main.async { [weak self] in self?.presenter.willDisplayRow(at: indexPath.row) }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presenter.didSelectRow(at: indexPath.row)
    }
}

// MARK: - Setup
private extension SearchViewController {
    func setupSearchBar() {
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.searchTextField.accessibilityIdentifier = "searchField"
    }

    func setupTableView() {
        tableView.register(DocumentTableViewCell.self)
        tableView.dataSource = dataSource
        tableView.delegate = self
        tableView.keyboardDismissMode = .onDrag
        tableView.separatorStyle = .singleLine
        tableView.backgroundView = placeholderView
        tableView.tableFooterView = pagingFooterView
        placeholderView.onRetry = { [weak self] in self?.presenter.didTapRetry() }
        pagingFooterView.onRetry = { [weak self] in self?.presenter.didTapRetry() }
    }

    private func makeDataSource() -> UITableViewDiffableDataSource<Section, DocumentRow> {
        UITableViewDiffableDataSource(tableView: tableView) { [imageLoader] tableView, indexPath, row in
            let cell = tableView.dequeue(DocumentTableViewCell.self, for: indexPath)
            cell.configure(with: row, imageLoader: imageLoader)
            return cell
        }
    }

    func show(rows: [DocumentRow], paging: PagingState = .idle) {
        // Only the rows that changed are updated, so adding a page doesn't disturb the ones on screen.
        var snapshot = NSDiffableDataSourceSnapshot<Section, DocumentRow>()
        snapshot.appendSections([.results])
        snapshot.appendItems(rows)
        dataSource.apply(snapshot, animatingDifferences: false)
        pagingFooterView.render(paging)
    }
}
