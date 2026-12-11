//
//  GenreListPresenter.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class GenreListPresenter {
    private let interactor: any GenreListInteracting
    private let router: any GenreListRouting

    private(set) var genres: [Genre] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private var hasLoaded = false

    var isInitialLoading: Bool { !hasLoaded || isLoading }

    init(interactor: any GenreListInteracting, router: any GenreListRouting) {
        self.interactor = interactor
        self.router = router
    }

    func load() async {
        guard !hasLoaded else { return }
        await fetch()
    }

    func retry() async {
        await fetch()
    }

    func select(_ genre: Genre) {
        router.showMovies(for: genre)
    }

    private func fetch() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }

        do {
            genres = try await interactor.genres()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
