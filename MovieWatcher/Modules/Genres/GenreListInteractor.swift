//
//  GenreListInteractor.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

@MainActor
protocol GenreListInteracting {
    func genres() async throws -> [Genre]
}

@MainActor
struct GenreListInteractor: GenreListInteracting {
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    func genres() async throws -> [Genre] {
        try await repository.genres()
    }
}
