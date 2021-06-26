//
//  UITableView.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

extension UITableView {
    func register<T: UITableViewCell>(type: T.Type) {
        register(UINib.init(nibName: T.nibName, bundle: nil), forCellReuseIdentifier: T.identifier)
    }
    
    func cell<T: UITableViewCell>() -> T? {
        return dequeueReusableCell(withIdentifier: T.identifier) as? T
    }
    func dequeueReusableCell<T: UITableViewCell>(for indexPath: IndexPath) -> T {
        guard let cell = dequeueReusableCell(withIdentifier: T.id, for: indexPath) as? T else {
            fatalError("\(T.self) is expected to have reusable identifier: \(T.id)")
        }
        return cell
    }
}

extension UITableViewCell {
    class var id: String {
        return "\(self)"
    }
}

extension UITableViewCell {
    class var nibName: String {
        return "\(self)"
    }
    class var identifier: String {
        return "\(self)"
    }
}
