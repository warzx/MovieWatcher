//
//  PosterImage.swift
//  MovieWatcher
//
//  Created by William on 11/12/26.
//

import SwiftUI

struct PosterImage: View {
    let path: String?
    let width: CGFloat

    var body: some View {
        AsyncImage(url: imageURL) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            Rectangle()
                .fill(.quinary)
        }
        .frame(width: width, height: width * 3 / 2)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityHidden(true)
    }

    private var imageURL: URL? {
        guard let path else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w342\(path)")
    }
}
