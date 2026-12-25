//
//  UITableView+Reusable.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

extension UITableView {
    /// Registers a cell whose nib and reuse identifier are both named after its class.
    func register<Cell: UITableViewCell>(_ type: Cell.Type) {
        let name = String(describing: type)
        register(UINib(nibName: name, bundle: nil), forCellReuseIdentifier: name)
    }

    func dequeue<Cell: UITableViewCell>(_ type: Cell.Type, for indexPath: IndexPath) -> Cell {
        let name = String(describing: type)
        guard let cell = dequeueReusableCell(withIdentifier: name, for: indexPath) as? Cell else {
            fatalError("\(name) must be registered before it is dequeued")
        }
        return cell
    }
}
