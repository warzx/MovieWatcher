//
//  MovieListPresenter.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class MovieListPresenter {
    let genre: Genre
    private let interactor: any MovieListInteracting
    private let router: any MovieListRouting

    private(set) var movies: [Movie] = []
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var errorMessage: String?

    private var nextPage = 1
    private var totalPages = 1
    private var hasLoaded = false

    var isInitialLoading: Bool { !hasLoaded || isLoading }

    init(genre: Genre, interactor: any MovieListInteracting, router: any MovieListRouting) {
        self.genre = genre
        self.interactor = interactor
        self.router = router
    }

    func load() async {
        guard !hasLoaded else { return }
        await fetch(page: 1)
    }

    func retry() async {
        await fetch(page: nextPage)
    }

    func loadMoreIfNeeded(after movie: Movie) async {
        guard hasLoaded,
              errorMessage == nil,
              movie.id == movies.last?.id,
              nextPage <= totalPages,
              !isLoading,
              !isLoadingMore else {
            return
        }
        await fetch(page: nextPage)
    }

    func select(_ movie: Movie) {
        router.showMovieDetail(id: movie.id)
    }

    private func fetch(page: Int) async {
        guard !isLoading, !isLoadingMore else { return }
        if movies.isEmpty {
            isLoading = true
        } else {
            isLoadingMore = true
        }
        errorMessage = nil
        defer {
            isLoading = false
            isLoadingMore = false
            hasLoaded = true
        }

        do {
            let result = try await interactor.movies(genreID: genre.id, page: page)
            movies += result.results
            nextPage = result.page + 1
            totalPages = result.totalPages
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
