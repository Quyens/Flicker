import Foundation

/// Explicit state representation for the Home screen (AGENTS.md Section 9).
public enum HomeState: Equatable, Sendable {
    case idle
    case loading
    case loaded(HomeFeedData)
    case empty
    case error(message: String)
}
