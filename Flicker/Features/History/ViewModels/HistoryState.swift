import Foundation

/// Explicit UI state representations for the Watch History screen (AGENTS.md Section 9).
public enum HistoryState: Equatable {
    case idle
    case loading
    case loaded([WatchHistoryItem])
    case empty
    case error(message: String)
}
