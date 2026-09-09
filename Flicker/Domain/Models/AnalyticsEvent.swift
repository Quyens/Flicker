import Foundation

/// Type of tracking events captured within Flicker (ROADMAP Phase 17).
public enum AnalyticsEventType: String, Codable, Sendable, CaseIterable {
    case appLaunch = "app_launch"
    case movieOpened = "movie_opened"
    case moviePlayed = "movie_played"
    case playbackCompleted = "playback_completed"
    case search = "search"
    case watchlistAction = "watchlist_action"
    case downloadAction = "download_action"
    case subscriptionConversion = "subscription_conversion"
}

/// A privacy-preserving on-device analytics event model.
public struct AnalyticsEvent: Identifiable, Codable, Sendable, Equatable {
    public let id: UUID
    public let type: AnalyticsEventType
    public let title: String
    public let subtitle: String
    public let parameters: [String: String]
    public let timestamp: Date
    
    public init(
        id: UUID = UUID(),
        type: AnalyticsEventType,
        title: String,
        subtitle: String,
        parameters: [String: String] = [:],
        timestamp: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.parameters = parameters
        self.timestamp = timestamp
    }
}

/// Aggregated usage statistics derived from tracking events for user transparency.
public struct AnalyticsInsights: Sendable, Equatable {
    public let totalMoviesOpened: Int
    public let totalMoviesPlayed: Int
    public let totalSearches: Int
    public let totalDownloads: Int
    public let totalWatchlistActions: Int
    public let recentEventsCount: Int
    
    public init(
        totalMoviesOpened: Int = 0,
        totalMoviesPlayed: Int = 0,
        totalSearches: Int = 0,
        totalDownloads: Int = 0,
        totalWatchlistActions: Int = 0,
        recentEventsCount: Int = 0
    ) {
        self.totalMoviesOpened = totalMoviesOpened
        self.totalMoviesPlayed = totalMoviesPlayed
        self.totalSearches = totalSearches
        self.totalDownloads = totalDownloads
        self.totalWatchlistActions = totalWatchlistActions
        self.recentEventsCount = recentEventsCount
    }
}
