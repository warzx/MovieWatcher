//
//  GenreListView.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

struct GenreListView: View {
    @State private var presenter: GenreListPresenter

    init(presenter: GenreListPresenter) {
        _presenter = State(initialValue: presenter)
    }

    var body: some View {
        Group {
            if presenter.isInitialLoading {
                LoadingView()
            } else if let errorMessage = presenter.errorMessage {
                ErrorStateView(title: "Unable to Load Genres", message: errorMessage) {
                    Task { await presenter.retry() }
                }
            } else if presenter.genres.isEmpty {
                ContentUnavailableView("No Genres", systemImage: "film")
            } else {
                List(presenter.genres) { genre in
                    Button {
                        presenter.select(genre)
                    } label: {
                        HStack {
                            Text(genre.name)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("Genres")
        .task { await presenter.load() }
    }
}
