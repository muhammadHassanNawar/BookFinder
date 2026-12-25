//
//  CoverTableViewCell.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

final class CoverTableViewCell: UITableViewCell {
    @IBOutlet private weak var coverImageView: CoverImageView!
    @IBOutlet private weak var isbnLabel: UILabel!

    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.cancel()
    }

    func configure(with cover: DocumentCover, imageLoader: ImageLoading) {
        isbnLabel.text = cover.isbn
        coverImageView.load(cover.imageURL, using: imageLoader)
    }
}
