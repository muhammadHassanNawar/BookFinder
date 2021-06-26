//
//  DocumentTableViewCell.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol DocumentsCellView {
    func configure(document: Document)
}

class DocumentTableViewCell: UITableViewCell {
    @IBOutlet weak var documentAuthorLabel: UILabel!
    @IBOutlet weak var documentTitleLabel: UILabel!
}

extension DocumentTableViewCell: DocumentsCellView {
    func configure(document: Document) {
        documentAuthorLabel.text = document.authorName?.joined(separator: ", ")
        documentTitleLabel.text = document.title
    }
}
