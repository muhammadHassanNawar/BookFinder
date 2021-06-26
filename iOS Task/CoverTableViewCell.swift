//
//  CoverTableViewCell.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol CoverCellView {
}

class CoverTableViewCell: UITableViewCell {
    @IBOutlet weak var isbnImageView: UIImageView!
    @IBOutlet weak var isbnLabel: UILabel!
}

extension CoverTableViewCell: CoverCellView {
}
