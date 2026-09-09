import Foundation

/// Mock implementation of MovieRepository returning realistic curated cinematic titles.
public final class MockMovieRepository: MovieRepository, @unchecked Sendable {
    private let movies: [Movie]
    private let simulatedDelayNanoseconds: UInt64
    
    public init(
        movies: [Movie] = MockData.allMovies,
        simulatedDelayNanoseconds: UInt64 = 50_000_000 // 50ms
    ) {
        self.movies = movies
        self.simulatedDelayNanoseconds = simulatedDelayNanoseconds
    }
    
    public func getTrendingMovies() async throws -> [Movie] {
        try await simulateDelay()
        return movies
    }
    
    public func getPopularMovies() async throws -> [Movie] {
        try await simulateDelay()
        return movies.sorted { $0.rating > $1.rating }
    }
    
    public func getFeaturedMovie() async throws -> Movie? {
        try await simulateDelay()
        return movies.first(where: { $0.isFeatured }) ?? movies.first
    }
    
    public func getMovieDetail(id: String) async throws -> Movie {
        try await simulateDelay()
        guard let movie = movies.first(where: { $0.id == id }) else {
            throw MovieError.notFound(id: id)
        }
        return movie
    }
    
    public func searchMovies(query: String) async throws -> [Movie] {
        try await simulateDelay()
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !trimmed.isEmpty else { return [] }
        return movies.filter {
            $0.title.lowercased().contains(trimmed) ||
            $0.overview.lowercased().contains(trimmed) ||
            $0.genres.contains { $0.name.lowercased().contains(trimmed) }
        }
    }
    
    public func getSimilarMovies(movieId: String) async throws -> [Movie] {
        try await simulateDelay()
        return movies.filter { $0.id != movieId }
    }
    
    public func getTopRatedMovies() async throws -> [Movie] {
        try await simulateDelay()
        return movies.filter { !$0.isComingSoon }.sorted { $0.rating > $1.rating }
    }
    
    public func getNewReleases() async throws -> [Movie] {
        try await simulateDelay()
        return movies.filter { !$0.isComingSoon }.sorted { ($0.releaseDate ?? "") > ($1.releaseDate ?? "") }
    }
    
    public func getComingSoonMovies() async throws -> [Movie] {
        try await simulateDelay()
        return movies.filter { $0.isComingSoon }
    }
    
    public func discoverMovies(filter: DiscoveryFilter) async throws -> [Movie] {
        try await simulateDelay()
        
        var result = movies
        
        // 1. Filter by category
        switch filter.category {
        case .all:
            break
        case .topRated:
            result = result.filter { !$0.isComingSoon && $0.rating >= 8.0 }
        case .newReleases:
            result = result.filter { !$0.isComingSoon && ($0.releaseYear == "2024" || $0.releaseYear == "2023") }
        case .comingSoon:
            result = result.filter { $0.isComingSoon }
        case .trending:
            result = result.filter { !$0.isComingSoon }
        }
        
        // 2. Filter by genre
        if let targetGenre = filter.genre {
            result = result.filter { movie in
                movie.genres.contains { $0.id == targetGenre.id || $0.name.lowercased() == targetGenre.name.lowercased() }
            }
        }
        
        // 3. Filter by country
        if let targetCountry = filter.country, !targetCountry.isEmpty {
            result = result.filter { movie in
                movie.country?.lowercased() == targetCountry.lowercased()
            }
        }
        
        // 4. Filter by year
        if let targetYear = filter.year, !targetYear.isEmpty {
            result = result.filter { movie in
                movie.releaseYear == targetYear
            }
        }
        
        // 5. Sort
        switch filter.sortOption {
        case .popular:
            result.sort { $0.voteCount > $1.voteCount }
        case .highestRated:
            result.sort { $0.rating > $1.rating }
        case .newest:
            result.sort { ($0.releaseDate ?? "") > ($1.releaseDate ?? "") }
        case .titleAZ:
            result.sort { $0.title.localizedCompare($1.title) == .orderedAscending }
        }
        
        return result
    }
    
    private func simulateDelay() async throws {
        if simulatedDelayNanoseconds > 0 {
            try await Task.sleep(nanoseconds: simulatedDelayNanoseconds)
        }
    }
}

public enum MovieError: LocalizedError, Sendable {
    case notFound(id: String)
    case networkFailure
    
    public var errorDescription: String? {
        switch self {
        case .notFound(let id):
            return "The requested movie with ID '\(id)' was not found."
        case .networkFailure:
            return "Unable to connect to the movie database service."
        }
    }
}
