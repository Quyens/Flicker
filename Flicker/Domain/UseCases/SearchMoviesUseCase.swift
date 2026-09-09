import Foundation

/// Use case executing movie search with multi-dimensional filtering and history saving (AGENTS.md Section 4 & 5).
public protocol SearchMoviesUseCase: Sendable {
    func execute(query: String, filter: SearchFilter?) async throws -> [Movie]
}

public final class DefaultSearchMoviesUseCase: SearchMoviesUseCase, Sendable {
    private let movieRepository: MovieRepository
    private let searchHistoryRepository: SearchHistoryRepository
    
    public init(
        movieRepository: MovieRepository,
        searchHistoryRepository: SearchHistoryRepository
    ) {
        self.movieRepository = movieRepository
        self.searchHistoryRepository = searchHistoryRepository
    }
    
    public func execute(query: String, filter: SearchFilter?) async throws -> [Movie] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Save valid search query to history
        if !trimmedQuery.isEmpty {
            await searchHistoryRepository.addSearch(query: trimmedQuery)
        }
        
        // Fetch candidates from repository
        let movies: [Movie]
        if trimmedQuery.isEmpty {
            // If query is empty but filter is active, fetch trending as base pool to filter
            if let filter, filter.isActive {
                movies = try await movieRepository.getTrendingMovies()
            } else {
                return []
            }
        } else {
            movies = try await movieRepository.searchMovies(query: trimmedQuery)
        }
        
        // Apply multi-dimensional filter if specified
        guard let filter, filter.isActive else {
            return movies
        }
        
        return movies.filter { movie in
            // Filter by Genre
            if let targetGenreId = filter.genreId {
                let matchesGenre = movie.genres.contains { $0.id == targetGenreId }
                if !matchesGenre { return false }
            }
            
            // Filter by Minimum Rating
            if let minRating = filter.minRating {
                if movie.rating < minRating { return false }
            }
            
            // Filter by Release Year
            if let targetYear = filter.releaseYear {
                if movie.releaseYear != String(targetYear) { return false }
            }
            
            return true
        }
    }
}
