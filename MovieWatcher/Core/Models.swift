//
//  Models.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

struct Genre: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let name: String
}

struct Movie: Decodable, Identifiable, Hashable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let voteAverage: Double
    let releaseDate: String?

    var releaseYear: String? {
        guard let releaseDate, !releaseDate.isEmpty else { return nil }
        return String(releaseDate.prefix(4))
    }
}

struct MovieDetail: Decodable, Identifiable, Sendable {
    let id: Int
    let title: String
    let overview: String
    let posterPath: String?
    let voteAverage: Double
    let releaseDate: String?
    let runtime: Int?
    let genres: [Genre]

    var releaseYear: String? {
        guard let releaseDate, !releaseDate.isEmpty else { return nil }
        return String(releaseDate.prefix(4))
    }

    var formattedRuntime: String? {
        guard let runtime, runtime > 0 else { return nil }
        return runtime >= 60 ? "\(runtime / 60)h \(runtime % 60)m" : "\(runtime)m"
    }
}

struct Review: Decodable, Identifiable, Hashable, Sendable {
    let id: String
    let author: String
    let content: String
    let authorDetails: AuthorDetails?

    struct AuthorDetails: Decodable, Hashable, Sendable {
        let rating: Double?
    }
}

struct Video: Decodable, Sendable {
    let key: String
    let site: String
    let type: String
    let official: Bool?
}

struct Page<Item: Decodable & Sendable>: Decodable, Sendable {
    let page: Int
    let totalPages: Int
    let results: [Item]
}
