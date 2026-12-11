//
//  AppRouter.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import Observation

enum Route: Hashable {
    case movies(Genre)
    case movieDetail(Int)
}

@MainActor
protocol GenreListRouting: AnyObject {
    func showMovies(for genre: Genre)
}

@MainActor
protocol MovieListRouting: AnyObject {
    func showMovieDetail(id: Int)
}

@MainActor
@Observable
final class AppRouter: GenreListRouting, MovieListRouting {
    var path: [Route] = []

    func showMovies(for genre: Genre) {
        path.append(.movies(genre))
    }

    func showMovieDetail(id: Int) {
        path.append(.movieDetail(id))
    }
}
