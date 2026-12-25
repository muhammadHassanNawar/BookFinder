//
//  DocumentTableViewCell.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

final class DocumentTableViewCell: UITableViewCell {
    @IBOutlet private weak var coverImageView: CoverImageView!
    @IBOutlet private weak var documentAuthorLabel: UILabel!
    @IBOutlet private weak var documentTitleLabel: UILabel!

    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.cancel()
    }

    func configure(with row: DocumentRow, imageLoader: ImageLoading) {
        documentTitleLabel.text = row.title
        documentAuthorLabel.text = row.subtitle
        coverImageView.load(row.thumbnailURL, using: imageLoader)
        accessoryType = .disclosureIndicator
    }
}
