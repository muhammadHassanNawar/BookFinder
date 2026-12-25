//
//  OpenLibraryAPI.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

/// The Open Library endpoints used by the app.
enum OpenLibraryAPI {
    /// Small enough to answer quickly, large enough to fill several screens.
    static let pageSize = 50

    private static let baseURL = URL(string: "https://openlibrary.org")!
    private static let coversBaseURL = URL(string: "https://covers.openlibrary.org/b")!

    static func search(_ query: SearchQuery, page: Int) -> Endpoint<SearchResponse> {
        Endpoint(baseURL: baseURL,
                 path: "search.json",
                 queryItems: [
                    URLQueryItem(name: query.type.rawValue, value: query.text),
                    URLQueryItem(name: "page", value: String(page)),
                    URLQueryItem(name: "limit", value: String(pageSize)),
                    // Ask for exactly what the app shows, instead of relying on the API's default fields.
                    URLQueryItem(name: "fields", value: "key,title,author_name,isbn,first_publish_year,cover_i")
                 ])
    }

    /// A large cover for one edition of a book.
    static func coverURL(isbn: String) -> URL? {
        coverURL(path: "isbn/\(isbn)-L.jpg")
    }

    /// A small cover for a row in the search results.
    static func thumbnailURL(coverID: Int) -> URL? {
        coverURL(path: "id/\(coverID)-M.jpg")
    }

    /// `default=false` makes the API answer 404 when it has no cover, instead of sending a blank image.
    private static func coverURL(path: String) -> URL? {
        var components = URLComponents(url: coversBaseURL.appendingPathComponent(path),
                                       resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "default", value: "false")]
        return components?.url
    }
}
