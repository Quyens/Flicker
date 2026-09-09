import Foundation

/// UseCase to fetch personalized clusters (Top Picks, Because You Watched, etc.)
public struct GetPersonalizedRecommendationsUseCase: Sendable {
    private let repository: RecommendationRepository
    
    public init(repository: RecommendationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> [RecommendationCluster] {
        try await repository.getPersonalizedClusters()
    }
}

/// UseCase to fetch similar movies for a given movie id
public struct GetSimilarMoviesUseCase: Sendable {
    private let repository: RecommendationRepository
    
    public init(repository: RecommendationRepository) {
        self.repository = repository
    }
    
    public func execute(movieId: String) async throws -> [Movie] {
        try await repository.getSimilarMovies(movieId: movieId)
    }
}

/// UseCase to execute natural language / mood queries
public struct GetSmartRecommendationsUseCase: Sendable {
    private let repository: RecommendationRepository
    
    public init(repository: RecommendationRepository) {
        self.repository = repository
    }
    
    public func execute(query: String) async throws -> [Movie] {
        try await repository.getSmartRecommendations(query: query)
    }
}

/// UseCase to retrieve user affinity profile
public struct GetUserAffinitiesUseCase: Sendable {
    private let repository: RecommendationRepository
    
    public init(repository: RecommendationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> UserAffinities {
        try await repository.getUserAffinities()
    }
}
