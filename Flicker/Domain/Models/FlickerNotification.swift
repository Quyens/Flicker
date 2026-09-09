import Foundation

/// Type categories of notifications supported by Flicker (Roadmap Phase 13).
public enum FlickerNotificationType: String, CaseIterable, Identifiable, Sendable, Codable {
    case newMovie = "New Movie"
    case newEpisode = "New Episode"
    case watchlistRelease = "Watchlist Release"
    case continueWatchingReminder = "Continue Watching"
    case system = "System"
    
    public var id: String { rawValue }
    
    public var iconName: String {
        switch self {
        case .newMovie: return "film.fill"
        case .newEpisode: return "tv.fill"
        case .watchlistRelease: return "bookmark.fill"
        case .continueWatchingReminder: return "play.circle.fill"
        case .system: return "bell.fill"
        }
    }
}

/// Central domain entity representing a user notification.
public struct FlickerNotification: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let type: FlickerNotificationType
    public let title: String
    public let message: String
    public let targetMovieId: String?
    public let thumbnailURL: URL?
    public let createdAt: Date
    public var isRead: Bool
    
    public init(
        id: String = UUID().uuidString,
        type: FlickerNotificationType,
        title: String,
        message: String,
        targetMovieId: String? = nil,
        thumbnailURL: URL? = nil,
        createdAt: Date = Date(),
        isRead: Bool = false
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.message = message
        self.targetMovieId = targetMovieId
        self.thumbnailURL = thumbnailURL
        self.createdAt = createdAt
        self.isRead = isRead
    }
    
    public var timeAgoDisplay: String {
        let interval = Date().timeIntervalSince(createdAt)
        if interval < 60 {
            return "Just now"
        } else if interval < 3600 {
            let mins = Int(interval / 60)
            return "\(mins)m ago"
        } else if interval < 86400 {
            let hours = Int(interval / 3600)
            return "\(hours)h ago"
        } else {
            let days = Int(interval / 86400)
            return "\(days)d ago"
        }
    }
}

/// User preferences for controlling delivery of distinct notification channels.
public struct NotificationPreferences: Equatable, Sendable, Codable {
    public var newMovies: Bool
    public var newEpisodes: Bool
    public var watchlistReleases: Bool
    public var continueWatchingReminders: Bool
    
    public init(
        newMovies: Bool = true,
        newEpisodes: Bool = true,
        watchlistReleases: Bool = true,
        continueWatchingReminders: Bool = true
    ) {
        self.newMovies = newMovies
        self.newEpisodes = newEpisodes
        self.watchlistReleases = watchlistReleases
        self.continueWatchingReminders = continueWatchingReminders
    }
}
