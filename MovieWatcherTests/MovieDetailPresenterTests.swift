//
//  MovieDetailPresenterTests.swift
//  MovieWatcherTests
//
//  Created by William on 11/12/26.
//

import Testing
@testable import MovieWatcher

@MainActor
@Suite
struct MovieDetailPresenterTests {
    @Test func loadShowsDetailReviewsAndTrailer() async {
        let interactor = MovieDetailInteractorStub()
        interactor.detailResult = .success(Sample.movieDetail())
        interactor.trailerResult = .success("trailer-key")
        interactor.reviewResults[1] = .success(Sample.reviewPage(page: 1, totalPages: 1, ids: ["r1"]))
        let presenter = MovieDetailPresenter(movieID: 1, interactor: interactor)

        await presenter.load()

        #expect(presenter.detail?.title == "Movie 1")
        #expect(presenter.reviews.map(\.id) == ["r1"])
        #expect(presenter.trailerKey == "trailer-key")
        #expect(presenter.errorMessage == nil)
    }

    @Test func reachingLastReviewLoadsNextPage() async throws {
        let interactor = MovieDetailInteractorStub()
        interactor.detailResult = .success(Sample.movieDetail())
        interactor.reviewResults[1] = .success(Sample.reviewPage(page: 1, totalPages: 2, ids: ["r1", "r2"]))
        interactor.reviewResults[2] = .success(Sample.reviewPage(page: 2, totalPages: 2, ids: ["r3"]))
        let presenter = MovieDetailPresenter(movieID: 1, interactor: interactor)
        await presenter.load()
        let lastReview = try #require(presenter.reviews.last)

        await presenter.loadMoreReviewsIfNeeded(after: lastReview)

        #expect(presenter.reviews.map(\.id) == ["r1", "r2", "r3"])
        #expect(interactor.requestedReviewPages == [1, 2])
    }

    @Test func detailFailureShowsError() async {
        let interactor = MovieDetailInteractorStub()
        interactor.detailResult = .failure(APIError.unauthorized)
        let presenter = MovieDetailPresenter(movieID: 1, interactor: interactor)

        await presenter.load()

        #expect(presenter.detail == nil)
        #expect(presenter.errorMessage == "TMDb rejected the API key.")
        #expect(interactor.requestedReviewPages.isEmpty)
    }

    @Test func reviewsFailureKeepsMovieVisible() async {
        let interactor = MovieDetailInteractorStub()
        interactor.detailResult = .success(Sample.movieDetail())
        interactor.reviewResults[1] = .failure(APIError.unexpectedStatus(500))
        let presenter = MovieDetailPresenter(movieID: 1, interactor: interactor)

        await presenter.load()

        #expect(presenter.detail != nil)
        #expect(presenter.errorMessage == nil)
        #expect(presenter.reviewsErrorMessage == "TMDb returned HTTP 500.")
    }

    @Test func emptyNextReviewPageKeepsPreviousReviews() async throws {
        let interactor = MovieDetailInteractorStub()
        interactor.detailResult = .success(Sample.movieDetail())
        interactor.reviewResults[1] = .success(Sample.reviewPage(page: 1, totalPages: 2, ids: ["r1"]))
        interactor.reviewResults[2] = .success(Sample.reviewPage(page: 2, totalPages: 2, ids: []))
        let presenter = MovieDetailPresenter(movieID: 1, interactor: interactor)
        await presenter.load()

        let lastReview = try #require(presenter.reviews.last)
        await presenter.loadMoreReviewsIfNeeded(after: lastReview)

        #expect(presenter.reviews.map(\.id) == ["r1"])
        #expect(presenter.reviewsErrorMessage == nil)
    }
}
