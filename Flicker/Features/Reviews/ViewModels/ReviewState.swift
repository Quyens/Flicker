import Foundation

/// Explicit UI state for Movie Reviews feature (AGENTS.md Section 9).
public enum ReviewState: Equatable, Sendable {
    case idle
    case loading
    case loaded(reviews: [Review], summary: MovieRatingSummary)
    case empty
    case error(String)
}
