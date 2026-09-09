import Foundation

/// Supported sorting options for user's Watchlist (ROADMAP Phase 8).
public enum WatchlistSortOption: String, CaseIterable, Identifiable, Sendable {
    case recentlyAdded = "Recently Added"
    case ratingHighToLow = "Highest Rating"
    case titleAZ = "Title (A-Z)"
    case releaseYear = "Release Year"
    
    public var id: String { rawValue }
    
    public var systemIcon: String {
        switch self {
        case .recentlyAdded:
            return "clock.arrow.circlepath"
        case .ratingHighToLow:
            return "star.fill"
        case .titleAZ:
            return "textformat.abc"
        case .releaseYear:
            return "calendar"
        }
    }
}
