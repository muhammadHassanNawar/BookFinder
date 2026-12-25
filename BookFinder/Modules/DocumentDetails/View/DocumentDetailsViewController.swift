//
//  DocumentDetailsViewController.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

final class DocumentDetailsViewController: UIViewController {
    private let presenter: DocumentDetailsPresenterProtocol
    private let imageLoader: ImageLoading
    private var sections: [DocumentDetailsSection] = []

    @IBOutlet private weak var tableView: UITableView!

    init(presenter: DocumentDetailsPresenterProtocol, imageLoader: ImageLoading) {
        self.presenter = presenter
        self.imageLoader = imageLoader
        super.init(nibName: String(describing: DocumentDetailsViewController.self), bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = NSLocalizedString("Document Details", comment: "")
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.register(TitleTableViewCell.self)
        tableView.register(CoverTableViewCell.self)
        presenter.viewDidLoad()
    }
}

// MARK: - DocumentDetailsView
extension DocumentDetailsViewController: DocumentDetailsView {
    func show(sections: [DocumentDetailsSection]) {
        self.sections = sections
        tableView.reloadData()
    }
}

// MARK: - UITableViewDataSource, UITableViewDelegate
extension DocumentDetailsViewController: UITableViewDataSource, UITableViewDelegate {
    func numberOfSections(in tableView: UITableView) -> Int {
        sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch sections[section] {
        case .title: return 1
        case .authors(let names): return names.count
        case .covers(let covers): return covers.count
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch sections[section] {
        case .title: return NSLocalizedString("Title", comment: "")
        case .authors: return NSLocalizedString("Authors", comment: "")
        case .covers: return NSLocalizedString("ISBNs", comment: "")
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch sections[indexPath.section] {
        case .title(let title):
            return makeTextCell(title, for: indexPath)
        case .authors(let names):
            return makeTextCell(names[indexPath.row], for: indexPath)
        case .covers(let covers):
            let cell = tableView.dequeue(CoverTableViewCell.self, for: indexPath)
            cell.configure(with: covers[indexPath.row], imageLoader: imageLoader)
            return cell
        }
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        switch sections[indexPath.section] {
        case .title(let title): presenter.didSelectTitle(title)
        case .authors(let names): presenter.didSelectAuthor(names[indexPath.row])
        case .covers: break
        }
    }

    private func makeTextCell(_ text: String, for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeue(TitleTableViewCell.self, for: indexPath)
        cell.configure(title: text)
        return cell
    }
}
