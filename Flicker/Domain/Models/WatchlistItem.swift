import Foundation

/// Model representing a movie saved to user's Watchlist with chronological metadata (ROADMAP Phase 8).
public struct WatchlistItem: Identifiable, Hashable, Sendable, Codable {
    public var id: String { movie.id }
    public let movie: Movie
    public let addedAt: Date
    
    public init(movie: Movie, addedAt: Date = Date()) {
        self.movie = movie
        self.addedAt = addedAt
    }
}
