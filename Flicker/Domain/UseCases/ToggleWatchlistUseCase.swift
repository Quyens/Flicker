import Foundation

/// Use case toggling movie presence in user's Watchlist (AGENTS.md Section 4 & 5).
public protocol ToggleWatchlistUseCase: Sendable {
    /// Toggles watchlist membership. Returns `true` if the movie is now in watchlist, `false` otherwise.
    func execute(movie: Movie) async throws -> Bool
}

public final class DefaultToggleWatchlistUseCase: ToggleWatchlistUseCase, Sendable {
    private let watchlistRepository: WatchlistRepository
    
    public init(watchlistRepository: WatchlistRepository) {
        self.watchlistRepository = watchlistRepository
    }
    
    public func execute(movie: Movie) async throws -> Bool {
        let isSaved = try await watchlistRepository.isInWatchlist(movieId: movie.id)
        if isSaved {
            try await watchlistRepository.removeFromWatchlist(movieId: movie.id)
            return false
        } else {
            try await watchlistRepository.addToWatchlist(movie: movie)
            return true
        }
    }
}
