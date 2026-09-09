import Foundation

/// Explicit UI state representations for movie search (AGENTS.md Section 9).
public enum SearchState: Equatable {
    case idle
    case searching
    case loaded([Movie])
    case empty(query: String)
    case error(message: String)
}
