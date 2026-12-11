//
//  MovieListView.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

struct MovieListView: View {
    @State private var presenter: MovieListPresenter

    init(presenter: MovieListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        Group {
            if presenter.isInitialLoading {
                LoadingView()
            } else if let errorMessage = presenter.errorMessage, presenter.movies.isEmpty {
                ErrorStateView(title: "Unable to Load Movies", message: errorMessage) {
                    Task { await presenter.retry() }
                }
            } else if presenter.movies.isEmpty {
                ContentUnavailableView(
                    "No Movies",
                    systemImage: "film",
                    description: Text("No movies found for \(presenter.genre.name).")
                )
            } else {
                List {
                    ForEach(presenter.movies) { movie in
                        Button {
                            presenter.select(movie)
                        } label: {
                            MovieRow(movie: movie)
                        }
                        .buttonStyle(.plain)
                        .onAppear {
                            Task { await presenter.loadMoreIfNeeded(after: movie) }
                        }
                    }
                    footer
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle(presenter.genre.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await presenter.load() }
    }

    @ViewBuilder
    private var footer: some View {
        if presenter.isLoadingMore {
            HStack {
                Spacer()
                ProgressView()
                Spacer()
            }
            .listRowSeparator(.hidden)
        } else if let errorMessage = presenter.errorMessage {
            VStack(spacing: 8) {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Button("Try Again") {
                    Task { await presenter.retry() }
                }
            }
            .frame(maxWidth: .infinity)
            .listRowSeparator(.hidden)
        }
    }
}

private struct MovieRow: View {
    let movie: Movie

    var body: some View {
        HStack(spacing: 12) {
            PosterImage(path: movie.posterPath, width: 56)
            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.headline)
                HStack(spacing: 4) {
                    if movie.voteAverage > 0 {
                        Image(systemName: "star.fill")
                            .imageScale(.small)
                            .accessibilityHidden(true)
                        Text(movie.voteAverage, format: .number.precision(.fractionLength(1)))
                        if movie.releaseYear != nil {
                            Text("·")
                        }
                    }
                    if let releaseYear = movie.releaseYear {
                        Text(releaseYear)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
    }
}
