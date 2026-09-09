import SwiftUI

/// Responsive grid displaying search results with movie cards and count header (ROADMAP Phase 7).
public struct SearchResultsGridView: View {
    let movies: [Movie]
    let onMovieSelected: (Movie) -> Void
    
    private let columns = [
        GridItem(.flexible(), spacing: FlickerSpacing.medium),
        GridItem(.flexible(), spacing: FlickerSpacing.medium)
    ]
    
    public init(
        movies: [Movie],
        onMovieSelected: @escaping (Movie) -> Void
    ) {
        self.movies = movies
        self.onMovieSelected = onMovieSelected
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            // Results Counter Header
            HStack {
                Text("\(movies.count) \(movies.count == 1 ? "Movie" : "Movies") Found")
                    .font(FlickerTypography.titleSmall)
                    .foregroundStyle(FlickerColors.textSecondary)
                
                Spacer()
            }
            .padding(.horizontal, FlickerSpacing.large)
            
            // Grid of Movie Cards
            LazyVGrid(columns: columns, spacing: FlickerSpacing.large) {
                ForEach(movies) { movie in
                    GeometryReader { proxy in
                        FlickerMovieCard(
                            title: movie.title,
                            posterURL: movie.posterURL,
                            rating: movie.rating,
                            releaseYear: "\(movie.releaseYear)",
                            genre: movie.genres.first?.name,
                            width: proxy.size.width
                        ) {
                            onMovieSelected(movie)
                        }
                    }
                    .frame(height: 270)
                }
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.bottom, FlickerSpacing.xxxLarge)
        }
    }
}
