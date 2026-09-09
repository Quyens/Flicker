import Foundation

/// Explicit state representation for the Movie Detail screen (AGENTS.md Section 9).
public enum MovieDetailState: Equatable, Sendable {
    case idle
    case loading
    case loaded(MovieDetailData)
    case error(message: String)
}
