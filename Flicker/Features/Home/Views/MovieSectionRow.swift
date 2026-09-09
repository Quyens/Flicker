import SwiftUI

/// Reusable horizontal movie section row used for Trending (ROADMAP 3.3) and Popular (ROADMAP 3.4).
public struct MovieSectionRow: View {
    private let title: String
    private let badgeText: String?
    private let movies: [Movie]
    private let onMovieSelected: (Movie) -> Void
    private let onSeeAllAction: (() -> Void)?
    
    public init(
        title: String,
        badgeText: String? = nil,
        movies: [Movie],
        onMovieSelected: @escaping (Movie) -> Void,
        onSeeAllAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.badgeText = badgeText
        self.movies = movies
        self.onMovieSelected = onMovieSelected
        self.onSeeAllAction = onSeeAllAction
    }
    
    public var body: some View {
        guard !movies.isEmpty else { return AnyView(EmptyView()) }
        
        return AnyView(
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(
                    title: title,
                    badgeText: badgeText,
                    seeAllAction: onSeeAllAction
                )
                
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: FlickerSpacing.medium) {
                        ForEach(movies) { movie in
                            FlickerMovieCard(
                                title: movie.title,
                                posterURL: movie.posterURL,
                                rating: movie.rating,
                                releaseYear: movie.releaseYear,
                                genre: movie.primaryGenreName,
                                width: 140
                            ) {
                                onMovieSelected(movie)
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
        )
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        MovieSectionRow(
            title: "Trending Now",
            badgeText: "Hot",
            movies: MockData.allMovies,
            onMovieSelected: { _ in },
            onSeeAllAction: {}
        )
    }
}
