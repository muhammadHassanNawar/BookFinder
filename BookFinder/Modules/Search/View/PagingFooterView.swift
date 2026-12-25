//
//  PagingFooterView.swift
//  BookFinder
//

import UIKit

/// Sits below the last result, showing that more are loading or offering to try again.
final class PagingFooterView: UIView {
    var onRetry: (() -> Void)?

    private let loadingIndicator = UIActivityIndicatorView(style: .medium)
    private let retryButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    func render(_ state: PagingState) {
        loadingIndicator.stopAnimating()
        retryButton.isHidden = true
        switch state {
        case .idle:
            break
        case .loading:
            loadingIndicator.startAnimating()
        case .failed(let message):
            retryButton.setTitle(message, for: .normal)
            retryButton.isHidden = false
        }
    }
}

private extension PagingFooterView {
    func setup() {
        frame.size.height = 64
        retryButton.titleLabel?.font = .preferredFont(forTextStyle: .subheadline)
        retryButton.titleLabel?.numberOfLines = 0
        retryButton.titleLabel?.textAlignment = .center
        retryButton.addTarget(self, action: #selector(didTapRetry), for: .touchUpInside)

        [loadingIndicator, retryButton].forEach { subview in
            subview.translatesAutoresizingMaskIntoConstraints = false
            addSubview(subview)
            NSLayoutConstraint.activate([
                subview.centerXAnchor.constraint(equalTo: centerXAnchor),
                subview.centerYAnchor.constraint(equalTo: centerYAnchor),
                subview.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor, constant: -32)
            ])
        }
    }

    @objc func didTapRetry() {
        onRetry?()
    }
}
