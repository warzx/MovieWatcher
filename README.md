# MovieWatcher

A small iOS app for browsing movies from [TMDb](https://www.themoviedb.org), built for a take-home interview task with SwiftUI and VIPER.

| Genres | Movies | Movie details |
| --- | --- | --- |
| ![Genres](Screenshots/genres.png) | ![Movies](Screenshots/movies.png) | ![Movie details](Screenshots/movie-detail.png) |

## Features

- Official movie genres from TMDb.
- Discover movies by genre, with endless scrolling.
- Movie details: poster, rating, year, runtime, genres and overview.
- Audience reviews, with endless scrolling.
- Official YouTube trailer, opened from the movie detail screen.
- Loading, empty, error and retry states, including missing and invalid API keys.

## Requirements

- Xcode 27 or later
- iOS 18 or later
- A TMDb v3 API key or v4 Read Access Token

## Setup

1. Copy the example secret file:

   ```sh
   cp MovieWatcher/Config/Secrets.example.plist MovieWatcher/Config/Secrets.plist
   ```

2. Replace `YOUR_TMDB_API_KEY` in `Secrets.plist` with your key.
3. Open `MovieWatcher.xcodeproj` and run on an iOS simulator.

`Secrets.plist` is ignored by Git. The app reads the key at runtime and shows a clear error state when it is missing.

## Tests

Presenter and repository tests use Swift Testing and stubbed dependencies. Run them from Xcode with <kbd>⌘U</kbd>, or:

```sh
xcodebuild test \
  -project MovieWatcher.xcodeproj \
  -scheme MovieWatcher \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro,OS=18.3.1'
```

## Architecture

```
View (SwiftUI) → Presenter (@Observable) → Interactor → Repository → TMDb
                       ↓
                    AppRouter (NavigationStack path)
```

- **View** renders state and forwards user actions.
- **Presenter** owns screen state, paging and error messages.
- **Interactor** exposes the repository to the presenter.
- **Repository** builds TMDb requests and decodes responses.
- **AppRouter** owns navigation between modules.

```
MovieWatcher/
├── AppConfig.swift          Reads the gitignored API key
├── AppRouter.swift          Routes and navigation path
├── RootView.swift           Composition root
├── Core/                    Models, networking, repository
├── Modules/
│   ├── Genres/
│   ├── Movies/
│   └── Detail/              Movie details, reviews and trailer
└── Components/              Shared loading, error and poster views
```

Technical choices: SwiftUI, Observation, async/await, URLSession, Swift Testing and SwiftLint's default rules. No third-party dependencies.

## Lint

```sh
swiftlint lint
```

The only configuration is excluding the local `build` directory.

This product uses the TMDb API but is not endorsed or certified by TMDb.
