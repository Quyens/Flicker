import Foundation

/// Repository protocol abstracting movie data fetching (AGENTS.md Section 5).
public protocol MovieRepository: Sendable {
    /// Retrieves trending movies for the discovery feed.
    func getTrendingMovies() async throws -> [Movie]
    
    /// Retrieves popular movies.
    func getPopularMovies() async throws -> [Movie]
    
    /// Retrieves featured/hero banner movie.
    func getFeaturedMovie() async throws -> Movie?
    
    /// Retrieves full detailed movie metadata by ID.
    func getMovieDetail(id: String) async throws -> Movie
    
    /// Searches movies matching the query text.
    func searchMovies(query: String) async throws -> [Movie]
    
    /// Retrieves similar or recommended movies based on a movie ID.
    func getSimilarMovies(movieId: String) async throws -> [Movie]
    
    /// Retrieves top rated cinematic titles.
    func getTopRatedMovies() async throws -> [Movie]
    
    /// Retrieves newly released movies.
    func getNewReleases() async throws -> [Movie]
    
    /// Retrieves upcoming titles (Coming Soon).
    func getComingSoonMovies() async throws -> [Movie]
    
    /// Discovers movies matching multi-criteria filter.
    func discoverMovies(filter: DiscoveryFilter) async throws -> [Movie]
}

