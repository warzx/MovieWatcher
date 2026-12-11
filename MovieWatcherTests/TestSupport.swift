//
//  TestSupport.swift
//  MovieWatcherTests
//
//  Created by William on 11/12/26.
//

import Foundation
@testable import MovieWatcher

@MainActor
final class GenreListInteractorStub: GenreListInteracting {
    var result: Result<[Genre], Error> = .success([])
    private(set) var callCount = 0

    func genres() async throws -> [Genre] {
        callCount += 1
        return try result.get()
    }
}

@MainActor
final class MovieListInteractorStub: MovieListInteracting {
    var pages: [Int: Result<Page<Movie>, Error>] = [:]
    private(set) var requestedPages: [Int] = []

    func movies(genreID: Int, page: Int) async throws -> Page<Movie> {
        requestedPages.append(page)
        guard let result = pages[page] else {
            return Page(page: page, totalPages: page, results: [])
        }
        return try result.get()
    }
}

@MainActor
final class MovieDetailInteractorStub: MovieDetailInteracting {
    var detailResult: Result<MovieDetail, Error> = .failure(APIError.decoding)
    var trailerResult: Result<String?, Error> = .success(nil)
    var reviewResults: [Int: Result<Page<Review>, Error>] = [:]
    private(set) var requestedReviewPages: [Int] = []

    func movieDetail(id: Int) async throws -> MovieDetail {
        try detailResult.get()
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        requestedReviewPages.append(page)
        guard let result = reviewResults[page] else {
            return Page(page: page, totalPages: 1, results: [])
        }
        return try result.get()
    }

    func trailerKey(movieID: Int) async throws -> String? {
        try trailerResult.get()
    }
}

@MainActor
final class RouterSpy: GenreListRouting, MovieListRouting {
    private(set) var selectedGenre: Genre?
    private(set) var selectedMovieID: Int?

    func showMovies(for genre: Genre) {
        selectedGenre = genre
    }

    func showMovieDetail(id: Int) {
        selectedMovieID = id
    }
}

enum Sample {
    static func genre(id: Int = 28, name: String = "Action") -> Genre {
        Genre(id: id, name: name)
    }

    static func movie(id: Int) -> Movie {
        Movie(
            id: id,
            title: "Movie \(id)",
            overview: "Overview \(id)",
            posterPath: nil,
            voteAverage: 7.5,
            releaseDate: "2024-01-01"
        )
    }

    static func moviePage(page: Int, totalPages: Int, ids: [Int]) -> Page<Movie> {
        Page(page: page, totalPages: totalPages, results: ids.map(movie))
    }

    static func movieDetail(id: Int = 1) -> MovieDetail {
        MovieDetail(
            id: id,
            title: "Movie \(id)",
            overview: "Overview",
            posterPath: nil,
            voteAverage: 8.1,
            releaseDate: "2024-05-01",
            runtime: 120,
            genres: [genre()]
        )
    }

    static func review(id: String) -> Review {
        Review(id: id, author: "Author \(id)", content: "Content \(id)", authorDetails: .init(rating: 8))
    }

    static func reviewPage(page: Int, totalPages: Int, ids: [String]) -> Page<Review> {
        Page(page: page, totalPages: totalPages, results: ids.map(review))
    }
}
