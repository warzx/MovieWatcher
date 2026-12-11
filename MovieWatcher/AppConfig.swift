//
//  AppConfig.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation

enum AppConfig {
    static let tmdbAPIKey: String = {
        guard let url = Bundle.main.url(forResource: "Secrets", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let secrets = try? PropertyListDecoder().decode(Secrets.self, from: data) else {
            return ""
        }
        return secrets.tmdbAPIKey
    }()

    private struct Secrets: Decodable {
        let tmdbAPIKey: String
    }
}
