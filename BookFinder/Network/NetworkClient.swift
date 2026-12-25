//
//  NetworkClient.swift
//  BookFinder
//
//  Created by Mohamed Hassan Nawar on 25/06/2021.
//

import Foundation

/// Work in progress that can be stopped.
protocol CancellableRequest: AnyObject {
    func cancel()
}

extension URLSessionTask: CancellableRequest {}

enum NetworkError: Error, Equatable {
    case invalidURL
    case offline
    case badStatus(Int)
    case invalidResponse
    case transport
}

protocol NetworkClientProtocol {
    /// Loads and decodes an endpoint. `completion` runs on the main queue, and never runs after a cancel.
    @discardableResult
    func load<Response>(_ endpoint: Endpoint<Response>,
                        completion: @escaping (Result<Response, NetworkError>) -> Void) -> CancellableRequest?
}

final class NetworkClient: NetworkClientProtocol {
    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    @discardableResult
    func load<Response>(_ endpoint: Endpoint<Response>,
                        completion: @escaping (Result<Response, NetworkError>) -> Void) -> CancellableRequest? {
        guard let url = endpoint.url else {
            DispatchQueue.main.async { completion(.failure(.invalidURL)) }
            return nil
        }
        let decoder = self.decoder
        let task = session.dataTask(with: url) { data, response, error in
            if (error as? URLError)?.code == .cancelled { return }
            let result: Result<Response, NetworkError> = Self.decode(data: data, response: response,
                                                                     error: error, decoder: decoder)
            DispatchQueue.main.async { completion(result) }
        }
        task.resume()
        return task
    }

    private static func decode<Response: Decodable>(data: Data?,
                                                    response: URLResponse?,
                                                    error: Error?,
                                                    decoder: JSONDecoder) -> Result<Response, NetworkError> {
        if let error = error {
            let offlineCodes: [URLError.Code] = [.notConnectedToInternet, .networkConnectionLost, .dataNotAllowed]
            let code = (error as? URLError)?.code
            return .failure(code.map(offlineCodes.contains) == true ? .offline : .transport)
        }
        guard let response = response as? HTTPURLResponse, let data = data else {
            return .failure(.invalidResponse)
        }
        guard (200..<300).contains(response.statusCode) else {
            return .failure(.badStatus(response.statusCode))
        }
        do {
            return .success(try decoder.decode(Response.self, from: data))
        } catch {
            return .failure(.invalidResponse)
        }
    }
}
