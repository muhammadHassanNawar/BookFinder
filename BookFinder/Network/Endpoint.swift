//
//  Endpoint.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

/// Describes a GET request and the type its response decodes to.
struct Endpoint<Response: Decodable> {
    private let baseURL: URL
    private let path: String
    private let queryItems: [URLQueryItem]

    init(baseURL: URL, path: String, queryItems: [URLQueryItem]) {
        self.baseURL = baseURL
        self.path = path
        self.queryItems = queryItems
    }

    /// The full URL, or `nil` if the parts don't form a valid one.
    var url: URL? {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path),
                                             resolvingAgainstBaseURL: false) else { return nil }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
            // URLComponents leaves "+" as is, but servers read it as a space ("C++" would become "C  ").
            components.percentEncodedQuery = components.percentEncodedQuery?
                .replacingOccurrences(of: "+", with: "%2B")
        }
        return components.url
    }
}
