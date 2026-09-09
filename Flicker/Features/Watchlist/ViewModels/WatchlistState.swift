import Foundation

/// Explicit UI state representations for the Watchlist screen (AGENTS.md Section 9).
public enum WatchlistState: Equatable {
    case idle
    case loading
    case loaded([WatchlistItem])
    case empty
    case error(message: String)
}
