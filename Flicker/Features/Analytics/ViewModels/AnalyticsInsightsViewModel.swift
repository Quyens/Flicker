import Foundation
import Observation

/// UI State for Analytics Usage Insights screen.
public enum AnalyticsInsightsState: Sendable, Equatable {
    case loading
    case loaded(insights: AnalyticsInsights, recentEvents: [AnalyticsEvent])
    case error(message: String)
}

/// ViewModel coordinating the retrieval and display of on-device usage analytics (ROADMAP Phase 17).
@Observable
@MainActor
public final class AnalyticsInsightsViewModel {
    public private(set) var state: AnalyticsInsightsState = .loading
    
    private let getInsightsUseCase: GetAnalyticsInsightsUseCase
    private let getRecentEventsUseCase: GetRecentEventsUseCase
    private let clearAnalyticsUseCase: ClearAnalyticsUseCase
    
    public init(
        getInsightsUseCase: GetAnalyticsInsightsUseCase? = nil,
        getRecentEventsUseCase: GetRecentEventsUseCase? = nil,
        clearAnalyticsUseCase: ClearAnalyticsUseCase? = nil
    ) {
        let repo = AppContainer.shared.analyticsRepository
        self.getInsightsUseCase = getInsightsUseCase ?? DefaultGetAnalyticsInsightsUseCase(analyticsRepository: repo)
        self.getRecentEventsUseCase = getRecentEventsUseCase ?? DefaultGetRecentEventsUseCase(analyticsRepository: repo)
        self.clearAnalyticsUseCase = clearAnalyticsUseCase ?? DefaultClearAnalyticsUseCase(analyticsRepository: repo)
    }
    
    public func loadData() async {
        state = .loading
        do {
            async let insightsTask = getInsightsUseCase.execute()
            async let eventsTask = getRecentEventsUseCase.execute(limit: 50)
            
            let (insights, events) = try await (insightsTask, eventsTask)
            state = .loaded(insights: insights, recentEvents: events)
        } catch {
            state = .error(message: error.localizedDescription)
        }
    }
    
    public func clearAllData() async {
        do {
            try await clearAnalyticsUseCase.execute()
            await loadData()
        } catch {
            state = .error(message: error.localizedDescription)
        }
    }
}
