//
//  UIImageView.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

extension UIImageView {
    
    func downloaded(from url: URL, contentMode mode: ContentMode = .scaleToFill) {
        contentMode = mode
        self.configureLoadingIndicator()
        DispatchQueue.global().async {
            URLSession.shared.dataTask(with: url) { data, response, error in
                guard
                    let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
                    let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
                    let data = data, error == nil,
                    let image = UIImage(data: data)
                else { return }
                DispatchQueue.main.async() { [weak self] in
                    self?.stopLoadingAnimation()
                    self?.image = image
                }
            }.resume()
        }
    }
    func downloaded(from link: String, contentMode mode: ContentMode = .scaleToFill) {
        guard let url = URL(string: link) else { return }
        downloaded(from: url, contentMode: mode)
    }
    
    func stopLoading() {
        stopLoadingAnimation()
    }
    
    func stopLoadingAnimation() {
        guard let currentIndicator = subviews.first as? UIActivityIndicatorView else { return }
        currentIndicator.stopAnimating()
    }
    
    fileprivate func configureLoadingIndicator() {
        if let currentIndicator = subviews.first as? UIActivityIndicatorView {
            currentIndicator.startAnimating()
            return
        }
        addIndicatorToTheCenter().startAnimating()
    }
    
    private func addIndicatorToTheCenter() -> UIActivityIndicatorView {
        let activityIndicator = UIActivityIndicatorView(style: UIActivityIndicatorView.Style.medium)
        self.addSubview(activityIndicator)
        activityIndicator.centerXAnchor.constraint(equalTo: self.centerXAnchor).isActive = true
        activityIndicator.centerYAnchor.constraint(equalTo: self.centerYAnchor).isActive = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        return activityIndicator
    }
    
}
