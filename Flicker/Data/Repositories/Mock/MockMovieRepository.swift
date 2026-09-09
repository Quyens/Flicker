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
