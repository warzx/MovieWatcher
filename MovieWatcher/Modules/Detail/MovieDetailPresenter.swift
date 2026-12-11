//
//  MovieDetailPresenter.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class MovieDetailPresenter {
    private let movieID: Int
    private let interactor: any MovieDetailInteracting

    private(set) var detail: MovieDetail?
    private(set) var reviews: [Review] = []
    private(set) var trailerKey: String?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    private(set) var isLoadingMoreReviews = false
    private(set) var reviewsErrorMessage: String?

    private var nextReviewPage = 1
    private var totalReviewPages = 1
    private var hasLoaded = false

    var isInitialLoading: Bool { !hasLoaded || isLoading }

    init(movieID: Int, interactor: any MovieDetailInteracting) {
        self.movieID = movieID
        self.interactor = interactor
    }

    func load() async {
        guard !hasLoaded else { return }
        await fetch()
    }

    func retry() async {
        await fetch()
    }

    func loadMoreReviewsIfNeeded(after review: Review) async {
        guard review.id == reviews.last?.id,
              reviewsErrorMessage == nil,
              nextReviewPage <= totalReviewPages,
              !isLoadingMoreReviews else {
            return
        }
        await fetchReviews(page: nextReviewPage)
    }

    func retryReviews() async {
        await fetchReviews(page: nextReviewPage)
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
            detail = try await interactor.movieDetail(id: movieID)
            trailerKey = try? await interactor.trailerKey(movieID: movieID)
            await fetchReviews(page: 1)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func fetchReviews(page: Int) async {
        guard !isLoadingMoreReviews else { return }
        isLoadingMoreReviews = true
        reviewsErrorMessage = nil
        defer { isLoadingMoreReviews = false }

        do {
            let result = try await interactor.reviews(movieID: movieID, page: page)
            reviews = page == 1 ? result.results : reviews + result.results
            nextReviewPage = result.page + 1
            totalReviewPages = result.totalPages
        } catch {
            reviewsErrorMessage = error.localizedDescription
        }
    }
}
