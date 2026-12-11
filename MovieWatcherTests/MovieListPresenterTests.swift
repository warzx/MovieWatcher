//
//  MovieListPresenterTests.swift
//  MovieWatcherTests
//
//  Created by William on 11/12/26.
//

import Testing
@testable import MovieWatcher

@MainActor
@Suite
struct MovieListPresenterTests {
    @Test func loadShowsFirstPage() async {
        let interactor = MovieListInteractorStub()
        interactor.pages[1] = .success(Sample.moviePage(page: 1, totalPages: 2, ids: [1, 2]))
        let presenter = MovieListPresenter(genre: Sample.genre(), interactor: interactor, router: RouterSpy())

        await presenter.load()

        #expect(presenter.movies.map(\.id) == [1, 2])
        #expect(presenter.errorMessage == nil)
        #expect(interactor.requestedPages == [1])
    }

    @Test func reachingLastMovieLoadsNextPage() async throws {
        let interactor = MovieListInteractorStub()
        interactor.pages[1] = .success(Sample.moviePage(page: 1, totalPages: 2, ids: [1, 2]))
        interactor.pages[2] = .success(Sample.moviePage(page: 2, totalPages: 2, ids: [3, 4]))
        let presenter = MovieListPresenter(genre: Sample.genre(), interactor: interactor, router: RouterSpy())
        await presenter.load()
        let lastMovie = try #require(presenter.movies.last)

        await presenter.loadMoreIfNeeded(after: lastMovie)

        #expect(presenter.movies.map(\.id) == [1, 2, 3, 4])
        #expect(interactor.requestedPages == [1, 2])
        #expect(presenter.isLoadingMore == false)
    }

    @Test func paginationStopsAtLastPage() async throws {
        let interactor = MovieListInteractorStub()
        interactor.pages[1] = .success(Sample.moviePage(page: 1, totalPages: 1, ids: [1]))
        let presenter = MovieListPresenter(genre: Sample.genre(), interactor: interactor, router: RouterSpy())
        await presenter.load()
        let lastMovie = try #require(presenter.movies.last)

        await presenter.loadMoreIfNeeded(after: lastMovie)

        #expect(interactor.requestedPages == [1])
    }

    @Test func failureShowsErrorAndRetryLoads() async {
        let interactor = MovieListInteractorStub()
        interactor.pages[1] = .failure(APIError.unexpectedStatus(500))
        let presenter = MovieListPresenter(genre: Sample.genre(), interactor: interactor, router: RouterSpy())

        await presenter.load()
        #expect(presenter.errorMessage == "TMDb returned HTTP 500.")

        interactor.pages[1] = .success(Sample.moviePage(page: 1, totalPages: 1, ids: [7]))
        await presenter.retry()

        #expect(presenter.movies.map(\.id) == [7])
        #expect(presenter.errorMessage == nil)
    }

    @Test func selectingMovieRoutesToDetail() async throws {
        let interactor = MovieListInteractorStub()
        interactor.pages[1] = .success(Sample.moviePage(page: 1, totalPages: 1, ids: [42]))
        let router = RouterSpy()
        let presenter = MovieListPresenter(genre: Sample.genre(), interactor: interactor, router: router)
        await presenter.load()
        let movie = try #require(presenter.movies.first)

        presenter.select(movie)

        #expect(router.selectedMovieID == 42)
    }
}
