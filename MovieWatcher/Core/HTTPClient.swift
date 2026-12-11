//
//  HTTPClient.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation

protocol HTTPClient: Sendable {
    func get(path: String, query: [String: String]) async throws -> Data
}

struct TMDbHTTPClient: HTTPClient {
    private let apiKey: String
    private let session: URLSession

    init(apiKey: String, session: URLSession = .shared) {
        self.apiKey = apiKey
        self.session = session
    }

    func get(path: String, query: [String: String]) async throws -> Data {
        guard !apiKey.isEmpty else { throw APIError.missingAPIKey }
        guard var components = URLComponents(string: "https://api.themoviedb.org/3/\(path)") else {
            throw APIError.invalidRequest
        }

        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        // Read access tokens are JWTs; v3 API keys go in the query string.
        let isReadAccessToken = apiKey.hasPrefix("eyJ")
        if !isReadAccessToken {
            components.queryItems?.append(URLQueryItem(name: "api_key", value: apiKey))
        }
        guard let url = components.url else { throw APIError.invalidRequest }

        var request = URLRequest(url: url)
        if isReadAccessToken {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw APIError.invalidRequest }

        switch httpResponse.statusCode {
        case 200..<300:
            return data
        case 401:
            throw APIError.unauthorized
        default:
            throw APIError.unexpectedStatus(httpResponse.statusCode)
        }
    }
}
