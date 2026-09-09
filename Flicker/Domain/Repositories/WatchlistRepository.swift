import Foundation

/// Repository protocol abstracting user watchlist persistence (AGENTS.md Section 5).
public protocol WatchlistRepository: Sendable {
    /// Retrieves all movies currently saved to the watchlist.
    func getWatchlist() async throws -> [Movie]
    
    /// Adds a movie to the user's watchlist.
    func addToWatchlist(movie: Movie) async throws
    
    /// Removes a movie from the watchlist by ID.
    func removeFromWatchlist(movieId: String) async throws
    
    /// Checks if a movie is currently in the watchlist.
    func isInWatchlist(movieId: String) async throws -> Bool
    
    /// Retrieves detailed watchlist items containing chronological added dates.
    func getWatchlistItems() async throws -> [WatchlistItem]
}

public extension WatchlistRepository {
    func getWatchlistItems() async throws -> [WatchlistItem] {
        let movies = try await getWatchlist()
        return movies.map { WatchlistItem(movie: $0) }
    }
}
