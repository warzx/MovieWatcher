//
//  GenreListPresenterTests.swift
//  MovieWatcherTests
//
//  Created by William on 11/12/26.
//

import Testing
@testable import MovieWatcher

@MainActor
@Suite
struct GenreListPresenterTests {
    @Test func loadShowsGenres() async {
        let interactor = GenreListInteractorStub()
        interactor.result = .success([Sample.genre(id: 28, name: "Action"), Sample.genre(id: 35, name: "Comedy")])
        let presenter = GenreListPresenter(interactor: interactor, router: RouterSpy())

        await presenter.load()

        #expect(presenter.genres.map(\.name) == ["Action", "Comedy"])
        #expect(presenter.errorMessage == nil)
        #expect(presenter.isLoading == false)
    }

    @Test func errorIsShownAndRetryLoads() async {
        let interactor = GenreListInteractorStub()
        interactor.result = .failure(APIError.unauthorized)
        let presenter = GenreListPresenter(interactor: interactor, router: RouterSpy())

        await presenter.load()
        #expect(presenter.errorMessage == "TMDb rejected the API key.")

        interactor.result = .success([Sample.genre()])
        await presenter.retry()

        #expect(presenter.genres == [Sample.genre()])
        #expect(presenter.errorMessage == nil)
    }

    @Test func selectingGenreRoutesToMovies() async {
        let router = RouterSpy()
        let presenter = GenreListPresenter(interactor: GenreListInteractorStub(), router: router)

        presenter.select(Sample.genre())

        #expect(router.selectedGenre == Sample.genre())
    }
}
