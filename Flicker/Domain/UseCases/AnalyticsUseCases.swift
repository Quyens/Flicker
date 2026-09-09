import Foundation

// MARK: - Track Event Use Case
public protocol TrackEventUseCase: Sendable {
    func execute(event: AnalyticsEvent) async throws
}

public struct DefaultTrackEventUseCase: TrackEventUseCase {
    private let analyticsRepository: AnalyticsRepository
    
    public init(analyticsRepository: AnalyticsRepository) {
        self.analyticsRepository = analyticsRepository
    }
    
    public func execute(event: AnalyticsEvent) async throws {
        try await analyticsRepository.track(event: event)
    }
}

// MARK: - Get Recent Events Use Case
public protocol GetRecentEventsUseCase: Sendable {
    func execute(limit: Int) async throws -> [AnalyticsEvent]
}

public struct DefaultGetRecentEventsUseCase: GetRecentEventsUseCase {
    private let analyticsRepository: AnalyticsRepository
    
    public init(analyticsRepository: AnalyticsRepository) {
        self.analyticsRepository = analyticsRepository
    }
    
    public func execute(limit: Int = 50) async throws -> [AnalyticsEvent] {
        try await analyticsRepository.getRecentEvents(limit: limit)
    }
}

// MARK: - Get Analytics Insights Use Case
public protocol GetAnalyticsInsightsUseCase: Sendable {
    func execute() async throws -> AnalyticsInsights
}

public struct DefaultGetAnalyticsInsightsUseCase: GetAnalyticsInsightsUseCase {
    private let analyticsRepository: AnalyticsRepository
    
    public init(analyticsRepository: AnalyticsRepository) {
        self.analyticsRepository = analyticsRepository
    }
    
    public func execute() async throws -> AnalyticsInsights {
        try await analyticsRepository.getInsights()
    }
}

// MARK: - Clear Analytics Use Case
public protocol ClearAnalyticsUseCase: Sendable {
    func execute() async throws
}

public struct DefaultClearAnalyticsUseCase: ClearAnalyticsUseCase {
    private let analyticsRepository: AnalyticsRepository
    
    public init(analyticsRepository: AnalyticsRepository) {
        self.analyticsRepository = analyticsRepository
    }
    
    public func execute() async throws {
        try await analyticsRepository.clearEvents()
    }
}
