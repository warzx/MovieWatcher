//
//  TMDbMovieRepositoryTests.swift
//  MovieWatcherTests
//
//  Created by William on 11/12/26.
//

import Foundation
import Testing
@testable import MovieWatcher

@Suite
struct TMDbMovieRepositoryTests {
    @Test func genresUseGenreEndpoint() async throws {
        let client = HTTPClientStub(
            json: #"{"genres":[{"id":28,"name":"Action"},{"id":35,"name":"Comedy"}]}"#
        )
        let repository = TMDbMovieRepository(client: client)

        let genres = try await repository.genres()

        #expect(genres.map(\.name) == ["Action", "Comedy"])
        let lastRequest = await client.lastRequest()
        let request = try #require(lastRequest)
        #expect(request.path == "genre/movie/list")
        #expect(request.query["language"] == "en-US")
    }

    @Test func moviesUseGenreAndPage() async throws {
        let client = HTTPClientStub(
            json: """
            {
              "page": 2,
              "total_pages": 4,
              "results": [{
                "id": 7,
                "title": "Heat",
                "overview": "A crew of thieves.",
                "poster_path": "/heat.jpg",
                "vote_average": 8.3,
                "release_date": "1995-12-15"
              }]
            }
            """
        )
        let repository = TMDbMovieRepository(client: client)

        let page = try await repository.movies(genreID: 80, page: 2)

        #expect(page.page == 2)
        #expect(page.totalPages == 4)
        #expect(page.results.first?.title == "Heat")
        #expect(page.results.first?.releaseYear == "1995")
        let lastRequest = await client.lastRequest()
        let request = try #require(lastRequest)
        #expect(request.path == "discover/movie")
        #expect(request.query["with_genres"] == "80")
        #expect(request.query["page"] == "2")
    }

    @Test func movieDetailDecodesPrimaryInformation() async throws {
        let client = HTTPClientStub(
            json: """
            {
              "id": 7,
              "title": "Heat",
              "overview": "A crew of thieves.",
              "poster_path": "/heat.jpg",
              "vote_average": 8.3,
              "release_date": "1995-12-15",
              "runtime": 170,
              "genres": [{"id": 80, "name": "Crime"}, {"id": 18, "name": "Drama"}]
            }
            """
        )
        let repository = TMDbMovieRepository(client: client)

        let detail = try await repository.movieDetail(id: 7)

        #expect(detail.title == "Heat")
        #expect(detail.runtime == 170)
        #expect(detail.formattedRuntime == "2h 50m")
        #expect(detail.genres.map(\.name) == ["Crime", "Drama"])
        let lastRequest = await client.lastRequest()
        #expect(lastRequest?.path == "movie/7")
    }

    @Test func reviewsDecodeAuthorAndRating() async throws {
        let client = HTTPClientStub(
            json: """
            {
              "page": 1,
              "total_pages": 2,
              "results": [{
                "id": "review-1",
                "author": "Jane",
                "content": "A masterpiece.",
                "author_details": {"rating": 9}
              }]
            }
            """
        )
        let repository = TMDbMovieRepository(client: client)

        let page = try await repository.reviews(movieID: 7, page: 1)

        #expect(page.totalPages == 2)
        #expect(page.results.first?.author == "Jane")
        #expect(page.results.first?.authorDetails?.rating == 9)
        let lastRequest = await client.lastRequest()
        #expect(lastRequest?.path == "movie/7/reviews")
        #expect(lastRequest?.query["page"] == "1")
    }

    @Test func trailerPrefersOfficialYouTubeTrailer() async throws {
        let client = HTTPClientStub(
            json: """
            {
              "results": [
                {"key": "teaser", "site": "YouTube", "type": "Teaser", "official": false},
                {"key": "trailer", "site": "YouTube", "type": "Trailer", "official": false},
                {"key": "official-trailer", "site": "YouTube", "type": "Trailer", "official": true},
                {"key": "vimeo", "site": "Vimeo", "type": "Trailer", "official": true}
              ]
            }
            """
        )
        let repository = TMDbMovieRepository(client: client)

        let key = try await repository.trailerKey(movieID: 7)

        #expect(key == "official-trailer")
        let lastRequest = await client.lastRequest()
        #expect(lastRequest?.path == "movie/7/videos")
    }

    @Test func malformedResponseThrowsDecodingError() async {
        let client = HTTPClientStub(json: #"{"genres":"not-an-array"}"#)
        let repository = TMDbMovieRepository(client: client)

        do {
            _ = try await repository.genres()
            Issue.record("Expected decoding to fail")
        } catch {
            #expect(error as? APIError == .decoding)
        }
    }

    @Test func clientErrorPropagates() async {
        let client = HTTPClientStub(error: .unauthorized)
        let repository = TMDbMovieRepository(client: client)

        do {
            _ = try await repository.genres()
            Issue.record("Expected the client error to be thrown")
        } catch {
            #expect(error as? APIError == .unauthorized)
        }
    }
}

private actor HTTPClientStub: HTTPClient {
    private let data: Data?
    private let error: APIError?
    private var request: Request?

    init(json: String) {
        data = Data(json.utf8)
        error = nil
    }

    init(error: APIError) {
        data = nil
        self.error = error
    }

    func get(path: String, query: [String: String]) async throws -> Data {
        request = Request(path: path, query: query)
        if let error {
            throw error
        }
        return data ?? Data()
    }

    func lastRequest() -> Request? {
        request
    }

    struct Request: Sendable {
        let path: String
        let query: [String: String]
    }
}
