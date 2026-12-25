//
//  ImageLoader.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import UIKit

protocol ImageLoading {
    /// Loads an image. `completion` runs on the main thread, and never runs after a cancel.
    /// Returns `nil` when the image was cached and `completion` has already run.
    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> CancellableRequest?
}

final class ImageLoader: ImageLoading {
    private let session: URLSession
    private let cache = NSCache<NSURL, UIImage>()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func loadImage(from url: URL, completion: @escaping (UIImage?) -> Void) -> CancellableRequest? {
        if let image = cache.object(forKey: url as NSURL) {
            completion(image)
            return nil
        }
        let cache = self.cache
        let task = session.dataTask(with: url) { data, response, error in
            if (error as? URLError)?.code == .cancelled { return }
            var image: UIImage?
            if (response as? HTTPURLResponse)?.statusCode == 200 {
                image = data.flatMap(UIImage.init(data:))
            }
            if let image = image {
                cache.setObject(image, forKey: url as NSURL)
            }
            DispatchQueue.main.async { completion(image) }
        }
        task.resume()
        return task
    }
}
