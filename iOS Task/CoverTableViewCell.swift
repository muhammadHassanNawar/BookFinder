//
//  CoverTableViewCell.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol CoverCellView {
    func configure(isbn: String)
}

class CoverTableViewCell: UITableViewCell {
    @IBOutlet weak var isbnImageView: UIImageView!
    @IBOutlet weak var isbnLabel: UILabel!
    
    override func prepareForReuse() {
        super.prepareForReuse()
        isbnImageView.image = nil
    }
}

extension CoverTableViewCell: CoverCellView {
    func configure(isbn: String) {
        isbnLabel.text = isbn
        isbnImageView.downloaded(from: HostService.getImageLink(isbn: isbn))
    }
}
