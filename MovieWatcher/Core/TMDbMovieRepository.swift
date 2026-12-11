//
//  TMDbMovieRepository.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation

protocol MovieRepository: Sendable {
    func genres() async throws -> [Genre]
    func movies(genreID: Int, page: Int) async throws -> Page<Movie>
    func movieDetail(id: Int) async throws -> MovieDetail
    func reviews(movieID: Int, page: Int) async throws -> Page<Review>
    func trailerKey(movieID: Int) async throws -> String?
}

struct TMDbMovieRepository: MovieRepository {
    private let client: any HTTPClient

    init(client: any HTTPClient) {
        self.client = client
    }

    func genres() async throws -> [Genre] {
        let response: GenresResponse = try await get("genre/movie/list", query: ["language": "en-US"])
        return response.genres
    }

    func movies(genreID: Int, page: Int) async throws -> Page<Movie> {
        try await get(
            "discover/movie",
            query: [
                "language": "en-US",
                "page": String(page),
                "sort_by": "popularity.desc",
                "with_genres": String(genreID)
            ]
        )
    }

    func movieDetail(id: Int) async throws -> MovieDetail {
        try await get("movie/\(id)", query: ["language": "en-US"])
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        try await get("movie/\(movieID)/reviews", query: ["page": String(page)])
    }

    func trailerKey(movieID: Int) async throws -> String? {
        let response: VideosResponse = try await get("movie/\(movieID)/videos", query: ["language": "en-US"])
        let youtubeVideos = response.results.filter { $0.site == "YouTube" }
        let trailer = youtubeVideos.first { $0.type == "Trailer" && $0.official == true }
            ?? youtubeVideos.first { $0.type == "Trailer" }
            ?? youtubeVideos.first { $0.type == "Teaser" }
        return trailer?.key
    }

    private func get<Response: Decodable & Sendable>(
        _ path: String,
        query: [String: String]
    ) async throws -> Response {
        let data = try await client.get(path: path, query: query)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}

private struct GenresResponse: Decodable {
    let genres: [Genre]
}

private struct VideosResponse: Decodable {
    let results: [Video]
}
