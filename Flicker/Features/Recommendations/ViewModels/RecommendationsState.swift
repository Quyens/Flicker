import Foundation

/// Explicit UI state for the recommendations screen adhering to AGENTS.md Section 9
public enum RecommendationsState: Sendable {
    case idle
    case loading
    case loaded(clusters: [RecommendationCluster], affinities: UserAffinities)
    case queryResults(query: String, movies: [Movie])
    case empty
    case error(String)
}
