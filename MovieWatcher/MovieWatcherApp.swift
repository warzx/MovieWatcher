//
//  MovieWatcherApp.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

@main
struct MovieWatcherApp: App {
    private let repository: any MovieRepository = TMDbMovieRepository(
        client: TMDbHTTPClient(apiKey: AppConfig.tmdbAPIKey)
    )

    var body: some Scene {
        WindowGroup {
            RootView(repository: repository)
                .tint(.primary)
        }
    }
}
