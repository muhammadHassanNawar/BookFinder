//
//  CoverImageView.swift
//  BookFinder
//

import UIKit

/// Shows a book cover: a spinner while it loads, and a book symbol when there isn't one.
final class CoverImageView: UIImageView {
    private static let missingCover = UIImage(systemName: "book.closed")
    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private var request: CancellableRequest?

    override func awakeFromNib() {
        super.awakeFromNib()
        tintColor = .tertiaryLabel
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(loadingIndicator)
        NSLayoutConstraint.activate([
            loadingIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    func load(_ url: URL?, using imageLoader: ImageLoading) {
        cancel()
        guard let url = url else {
            show(nil)
            return
        }
        loadingIndicator.startAnimating()
        request = imageLoader.loadImage(from: url) { [weak self] image in
            self?.show(image)
        }
    }

    /// Call when a cell is reused, so a slow download can't put another book's cover in its row.
    func cancel() {
        request?.cancel()
        request = nil
        image = nil
        loadingIndicator.stopAnimating()
    }

    private func show(_ cover: UIImage?) {
        loadingIndicator.stopAnimating()
        image = cover ?? Self.missingCover
    }
}
