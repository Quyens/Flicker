import Foundation

/// Explicit UI state for the Discovery feature (AGENTS.md Section 9).
public enum DiscoveryState: Equatable, Sendable {
    case idle
    case loading
    case loaded(movies: [Movie])
    case empty(DiscoveryFilter)
    case error(String)
}
