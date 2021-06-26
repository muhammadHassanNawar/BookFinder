//
//  HostService.swift
//  iOS Task
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

struct HostService {
    static func getBaseURL() -> String {
        return "http://openlibrary.org/"
    }
    static var headers: [String: String] { [:] }
    
}
