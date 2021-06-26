//
//  TitleTableViewCell.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol TitleCellView {
    func configure(title: String)
}

class TitleTableViewCell: UITableViewCell {
    @IBOutlet weak var titleLabel: UILabel!
}

extension TitleTableViewCell: TitleCellView {
    func configure(title: String) {
        titleLabel.text = title
    }
}
