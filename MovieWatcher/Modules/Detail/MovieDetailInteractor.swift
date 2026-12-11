//
//  MovieDetailInteractor.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

@MainActor
protocol MovieDetailInteracting {
    func movieDetail(id: Int) async throws -> MovieDetail
    func reviews(movieID: Int, page: Int) async throws -> Page<Review>
    func trailerKey(movieID: Int) async throws -> String?
}

@MainActor
struct MovieDetailInteractor: MovieDetailInteracting {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func movieDetail(id: Int) async throws -> MovieDetail {
        try await repository.movieDetail(id: id)
    }

    func reviews(movieID: Int, page: Int) async throws -> Page<Review> {
        try await repository.reviews(movieID: movieID, page: page)
    }

    func trailerKey(movieID: Int) async throws -> String? {
        try await repository.trailerKey(movieID: movieID)
    }
}
