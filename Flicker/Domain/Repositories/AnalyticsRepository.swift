import Foundation

/// Repository protocol handling on-device event analytics storage and insights retrieval (ROADMAP Phase 17).
public protocol AnalyticsRepository: Sendable {
    /// Track a new non-sensitive analytics event.
    func track(event: AnalyticsEvent) async throws
    
    /// Retrieve recent analytics events (FIFO ordered, newest first).
    func getRecentEvents(limit: Int) async throws -> [AnalyticsEvent]
    
    /// Calculate privacy-friendly aggregated usage statistics.
    func getInsights() async throws -> AnalyticsInsights
    
    /// Clear all stored analytics events for user privacy control.
    func clearEvents() async throws
}
