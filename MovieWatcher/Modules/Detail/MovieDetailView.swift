//
//  MovieDetailView.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

struct MovieDetailView: View {
    @State private var presenter: MovieDetailPresenter

    init(presenter: MovieDetailPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        Group {
            if presenter.isInitialLoading {
                LoadingView()
            } else if let errorMessage = presenter.errorMessage {
                ErrorStateView(title: "Unable to Load Movie", message: errorMessage) {
                    Task { await presenter.retry() }
                }
            } else if let movie = presenter.detail {
                content(for: movie)
            }
        }
        .navigationTitle(presenter.detail?.title ?? "Details")
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.load() }
    }

    private func content(for movie: MovieDetail) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                header(for: movie)
                if !movie.overview.isEmpty {
                    Text(movie.overview)
                }
                if let trailerKey = presenter.trailerKey,
                   let trailerURL = URL(string: "https://www.youtube.com/watch?v=\(trailerKey)") {
                    Link(destination: trailerURL) {
                        Label("Watch Trailer", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                reviewsSection
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func header(for movie: MovieDetail) -> some View {
        HStack(alignment: .top, spacing: 16) {
            PosterImage(path: movie.posterPath, width: 110)
            VStack(alignment: .leading, spacing: 8) {
                Text(movie.title)
                    .font(.title2.bold())
                if let metadata = metadata(for: movie) {
                    Text(metadata)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                if movie.voteAverage > 0 {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .imageScale(.small)
                            .accessibilityHidden(true)
                        Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                if !movie.genres.isEmpty {
                    Text(movie.genres.map(\.name).joined(separator: ", "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func metadata(for movie: MovieDetail) -> String? {
        let parts = [movie.releaseYear, movie.formattedRuntime].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    @ViewBuilder
    private var reviewsSection: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            Text("Reviews")
                .font(.title3.bold())

            if presenter.reviews.isEmpty {
                if let reviewsErrorMessage = presenter.reviewsErrorMessage {
                    ErrorStateView(title: "Unable to Load Reviews", message: reviewsErrorMessage) {
                        Task { await presenter.retryReviews() }
                    }
                } else {
                    Text("No reviews yet.")
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(presenter.reviews) { review in
                    ReviewRow(review: review)
                        .onAppear {
                            Task { await presenter.loadMoreReviewsIfNeeded(after: review) }
                        }
                    Divider()
                }
                if presenter.isLoadingMoreReviews {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else if let reviewsErrorMessage = presenter.reviewsErrorMessage {
                    VStack(spacing: 8) {
                        Text(reviewsErrorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("Try Again") {
                            Task { await presenter.retryReviews() }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

private struct ReviewRow: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(review.author)
                    .font(.subheadline.bold())
                Spacer()
                if let rating = review.authorDetails?.rating {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .imageScale(.small)
                            .accessibilityHidden(true)
                        Text(rating, format: .number.precision(.fractionLength(1)))
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            }
            Text(review.content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
