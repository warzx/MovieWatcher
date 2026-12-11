//
//  MovieListInteractor.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

@MainActor
protocol MovieListInteracting {
    func movies(genreID: Int, page: Int) async throws -> Page<Movie>
}

@MainActor
struct MovieListInteractor: MovieListInteracting {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func movies(genreID: Int, page: Int) async throws -> Page<Movie> {
        try await repository.movies(genreID: genreID, page: page)
    }
}
