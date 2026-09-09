import Foundation

/// Repository protocol for personalized recommendations and smart queries
public protocol RecommendationRepository: Sendable {
    /// Generates personalized recommendation clusters based on history, watchlist, and ratings
    func getPersonalizedClusters() async throws -> [RecommendationCluster]
    
    /// Finds similar movies to a specific title
    func getSimilarMovies(movieId: String) async throws -> [Movie]
    
    /// Parses natural language query or mood and returns matching movie recommendations
    func getSmartRecommendations(query: String) async throws -> [Movie]
    
    /// Computes aggregated user affinities
    func getUserAffinities() async throws -> UserAffinities
}
