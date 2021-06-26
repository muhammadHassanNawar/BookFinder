//
//  SearchViewController.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol SearchView: AnyObject {
}

class SearchViewController: UIViewController {
    var presenter: SearchPresenter?
    @IBOutlet weak var loadingView: UIActivityIndicatorView!
    @IBOutlet weak var searchTermsField: UISearchBar!
    @IBOutlet weak var documentsTableView: UITableView!{
        didSet {
            setupTableView()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Documents"
        setupSearchBar()
    }
}


extension SearchViewController: UISearchBarDelegate {
    func setupSearchBar() {
        searchTermsField.delegate = self
        searchTermsField.barTintColor = UIColor.clear
        searchTermsField.searchTextField.textColor = .black
        searchTermsField.backgroundColor = UIColor.clear
        searchTermsField.isTranslucent = true
        searchTermsField.setBackgroundImage(UIImage(), for: .any, barMetrics: .default)
        searchTermsField.showsCancelButton = true
        let toolbar = UIToolbar()
        let flexSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace,
                                        target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: NSLocalizedString("Cancel", comment: ""), style: .done,
                                         target: self, action: #selector(clickCancelButtonOnKeyboard))
        toolbar.setItems([flexSpace, doneButton], animated: true)
        toolbar.sizeToFit()
        searchTermsField.inputAccessoryView = toolbar
    }
    
    @objc func clickCancelButtonOnKeyboard() {
        print("click cancel")
    }
}


extension SearchViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 5
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        return getConfiguredDocumentCell(tableView: tableView, for: indexPath)
    }
    
    func getConfiguredDocumentCell(tableView: UITableView, for index: IndexPath) -> UITableViewCell {
        let cell: DocumentTableViewCell? = tableView.dequeueReusableCell(for: index)
        return cell ?? UITableViewCell()
    }
    
    func setupTableView() {
        documentsTableView.delegate = self
        documentsTableView.dataSource = self
        documentsTableView.separatorStyle = .singleLine
        documentsTableView.separatorColor = .gray
        documentsTableView.keyboardDismissMode = .onDrag
        documentsTableView.tableFooterView = UIView()
        documentsTableView?.register(type: DocumentTableViewCell.self)
    }
}

