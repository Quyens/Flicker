import Foundation

/// Centralized analytics coordinator providing convenient methods for tracking non-sensitive events (ROADMAP Phase 17).
public final class AnalyticsService: Sendable {
    public static let shared = AnalyticsService()
    
    private init() {}
    
    /// Track an event safely and asynchronously using the configured analytics repository.
    public func track(type: AnalyticsEventType, title: String, subtitle: String, parameters: [String: String] = [:]) {
        let event = AnalyticsEvent(
            type: type,
            title: title,
            subtitle: subtitle,
            parameters: parameters,
            timestamp: Date()
        )
        
        AppLogger.analytics.info("[Analytics] Tracked: \(type.rawValue, privacy: .public) | \(title, privacy: .public) - \(subtitle, privacy: .public)")
        
        Task {
            do {
                try await AppContainer.shared.analyticsRepository.track(event: event)
            } catch {
                AppLogger.analytics.error("[Analytics] Failed to save event: \(error.localizedDescription, privacy: .public)")
            }
        }
    }
}
