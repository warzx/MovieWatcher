//
//  APIError.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation

enum APIError: LocalizedError, Equatable {
    case missingAPIKey
    case unauthorized
    case invalidRequest
    case unexpectedStatus(Int)
    case decoding

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Add your TMDb API key to Config/Secrets.plist."
        case .unauthorized:
            return "TMDb rejected the API key."
        case .invalidRequest:
            return "The request couldn't be created."
        case .unexpectedStatus(let statusCode):
            return "TMDb returned HTTP \(statusCode)."
        case .decoding:
            return "TMDb returned an unexpected response."
        }
    }
}
