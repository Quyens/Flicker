import SwiftUI

/// Section displaying similar / recommended movie titles.
public struct SimilarMoviesSection: View {
    private let movies: [Movie]
    private let onSelectMovie: (Movie) -> Void
    
    public init(movies: [Movie], onSelectMovie: @escaping (Movie) -> Void) {
        self.movies = movies
        self.onSelectMovie = onSelectMovie
    }
    
    public var body: some View {
        guard !movies.isEmpty else { return AnyView(EmptyView()) }
        
        return AnyView(
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "More Like This")
                
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: FlickerSpacing.medium) {
                        ForEach(movies) { movie in
                            FlickerMovieCard(
                                title: movie.title,
                                posterURL: movie.posterURL,
                                rating: movie.rating,
                                releaseYear: movie.releaseYear,
                                genre: movie.primaryGenreName,
                                width: 130
                            ) {
                                onSelectMovie(movie)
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
        SimilarMoviesSection(movies: MockData.allMovies) { _ in }
    }
}
