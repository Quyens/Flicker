import Foundation

/// Defines the category or reasoning behind a recommendation cluster
public enum RecommendationType: Hashable, Sendable {
    case forYou
    case becauseYouWatched(movieTitle: String)
    case topGenre(genreName: String)
    case actorAffinity(actorName: String)
    case similarTitles(movieTitle: String)
    case smartQuery(query: String)
    
    public var iconName: String {
        switch self {
        case .forYou:
            return "sparkles"
        case .becauseYouWatched:
            return "clock.arrow.circlepath"
        case .topGenre:
            return "tag.fill"
        case .actorAffinity:
            return "person.2.fill"
        case .similarTitles:
            return "film.stack"
        case .smartQuery:
            return "wand.and.stars"
        }
    }
}

/// A grouped cluster of recommended movies with visual metadata
public struct RecommendationCluster: Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let badge: String?
    public let type: RecommendationType
    public let movies: [Movie]
    
    public init(
        id: String = UUID().uuidString,
        title: String,
        subtitle: String,
        badge: String? = nil,
        type: RecommendationType,
        movies: [Movie]
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.badge = badge
        self.type = type
        self.movies = movies
    }
}

/// Summarized user affinities derived from viewing habits, ratings, and watchlist
public struct UserAffinities: Sendable {
    public let favoriteGenres: [Genre]
    public let favoriteActors: [String]
    public let favoriteDirectors: [String]
    public let averageWatchedRating: Double
    public let totalItemsAnalyzed: Int
    
    public init(
        favoriteGenres: [Genre] = [],
        favoriteActors: [String] = [],
        favoriteDirectors: [String] = [],
        averageWatchedRating: Double = 0.0,
        totalItemsAnalyzed: Int = 0
    ) {
        self.favoriteGenres = favoriteGenres
        self.favoriteActors = favoriteActors
        self.favoriteDirectors = favoriteDirectors
        self.averageWatchedRating = averageWatchedRating
        self.totalItemsAnalyzed = totalItemsAnalyzed
    }
}

/// Extracted semantic intent from natural language query
public struct SmartQueryIntent: Sendable {
    public let rawQuery: String
    public let targetGenres: [Genre]
    public let maxDurationMinutes: Int?
    public let minRating: Double?
    public let targetActorOrDirector: String?
    public let moodKeywords: [String]
    
    public init(
        rawQuery: String,
        targetGenres: [Genre] = [],
        maxDurationMinutes: Int? = nil,
        minRating: Double? = nil,
        targetActorOrDirector: String? = nil,
        moodKeywords: [String] = []
    ) {
        self.rawQuery = rawQuery
        self.targetGenres = targetGenres
        self.maxDurationMinutes = maxDurationMinutes
        self.minRating = minRating
        self.targetActorOrDirector = targetActorOrDirector
        self.moodKeywords = moodKeywords
    }
}
