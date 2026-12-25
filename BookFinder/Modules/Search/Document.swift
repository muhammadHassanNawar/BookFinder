//
//  Document.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 26/06/2021.
//

import Foundation

struct Document: Decodable, Equatable, Identifiable {
    let id: String
    let title: String?
    let authorNames: [String]?
    let isbns: [String]?
    let firstPublishYear: Int?
    let coverID: Int?

    private enum CodingKeys: String, CodingKey {
        case id = "key"
        case title
        case authorNames = "author_name"
        case isbns = "isbn"
        case firstPublishYear = "first_publish_year"
        case coverID = "cover_i"
    }
}

struct SearchResponse: Decodable, Equatable {
    let docs: [Document]
    /// How many documents match in total, across all pages.
    let numFound: Int
}

struct SearchQuery: Equatable {
    let text: String
    let type: SearchType
}

/// What a search matches against. The raw value is the API's parameter name.
enum SearchType: String {
    case anything = "q"
    case title
    case author
}
