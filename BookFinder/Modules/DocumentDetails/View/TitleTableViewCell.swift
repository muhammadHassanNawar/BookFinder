//
//  TitleTableViewCell.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

final class TitleTableViewCell: UITableViewCell {
    @IBOutlet private weak var titleLabel: UILabel!

    func configure(title: String) {
        titleLabel.text = title
        accessoryType = .disclosureIndicator
        accessibilityHint = NSLocalizedString("Shows related documents", comment: "")
    }
}
