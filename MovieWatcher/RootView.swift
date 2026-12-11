//
//  RootView.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

struct RootView: View {
    @State private var router = AppRouter()
    private let repository: any MovieRepository

    init(repository: any MovieRepository) {
        self.repository = repository
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            GenreListView(
                presenter: GenreListPresenter(
                    interactor: GenreListInteractor(repository: repository),
                    router: router
                )
            )
            .navigationDestination(for: Route.self) { route in
                destination(for: route)
            }
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .movies(let genre):
            MovieListView(
                presenter: MovieListPresenter(
                    genre: genre,
                    interactor: MovieListInteractor(repository: repository),
                    router: router
                )
            )
        case .movieDetail(let id):
            MovieDetailView(
                presenter: MovieDetailPresenter(
                    movieID: id,
                    interactor: MovieDetailInteractor(repository: repository)
                )
            )
        }
    }
}
