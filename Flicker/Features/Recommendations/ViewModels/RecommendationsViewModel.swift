import Foundation
import Observation

/// MainActor ViewModel managing recommendation state, personalized clusters, and smart AI query intents
@Observable
@MainActor
public final class RecommendationsViewModel {
    public private(set) var state: RecommendationsState = .idle
    public var queryText: String = ""
    public private(set) var quickPrompts: [String] = [
        "🚀 Like Interstellar",
        "⏱️ Short thriller (<110m)",
        "🍿 Funny comedy tonight",
        "🌟 Critically acclaimed",
        "🎭 Movies with Cillian Murphy"
    ]
    
    private let getPersonalizedRecommendationsUseCase: GetPersonalizedRecommendationsUseCase
    private let getSmartRecommendationsUseCase: GetSmartRecommendationsUseCase
    private let getUserAffinitiesUseCase: GetUserAffinitiesUseCase
    
    public init(
        recommendationRepository: RecommendationRepository? = nil
    ) {
        let repo = recommendationRepository ?? AppContainer.shared.recommendationRepository
        self.getPersonalizedRecommendationsUseCase = GetPersonalizedRecommendationsUseCase(repository: repo)
        self.getSmartRecommendationsUseCase = GetSmartRecommendationsUseCase(repository: repo)
        self.getUserAffinitiesUseCase = GetUserAffinitiesUseCase(repository: repo)
    }
    
    /// Loads user personalized clusters and affinities
    public func loadRecommendations() async {
        state = .loading
        do {
            async let clustersFetch = getPersonalizedRecommendationsUseCase.execute()
            async let affinitiesFetch = getUserAffinitiesUseCase.execute()
            
            let clusters = try await clustersFetch
            let affinities = try await affinitiesFetch
            
            if clusters.isEmpty {
                state = .empty
            } else {
                state = .loaded(clusters: clusters, affinities: affinities)
            }
        } catch {
            state = .error(error.localizedDescription)
        }
    }
    
    /// Searches movies using natural language intent / smart queries
    public func performSmartQuery(_ query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            await loadRecommendations()
            return
        }
        
        queryText = trimmed
        state = .loading
        do {
            let matches = try await getSmartRecommendationsUseCase.execute(query: trimmed)
            if matches.isEmpty {
                state = .empty
            } else {
                state = .queryResults(query: trimmed, movies: matches)
            }
        } catch {
            state = .error("Không thể phân tích yêu cầu: \(error.localizedDescription)")
        }
    }
    
    /// Clears active query and returns to personalized clusters
    public func clearQuery() async {
        queryText = ""
        await loadRecommendations()
    }
}
