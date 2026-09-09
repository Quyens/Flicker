import Foundation

/// Central domain entity representing a movie or television title in Flicker.
public struct Movie: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let title: String
    public let overview: String
    public let posterURL: URL?
    public let backdropURL: URL?
    public let rating: Double
    public let voteCount: Int
    public let releaseYear: String
    public let releaseDate: String?
    public let runtimeMinutes: Int?
    public let genres: [Genre]
    public let cast: [Person]
    public let directors: [Person]
    public let trailerURL: URL?
    public let videoURL: URL?
    public let seasons: [Season]?
    public let isFeatured: Bool
    public let country: String?
    public let isComingSoon: Bool
    
    public init(
        id: String,
        title: String,
        overview: String,
        posterURL: URL? = nil,
        backdropURL: URL? = nil,
        rating: Double = 0.0,
        voteCount: Int = 0,
        releaseYear: String,
        releaseDate: String? = nil,
        runtimeMinutes: Int? = nil,
        genres: [Genre] = [],
        cast: [Person] = [],
        directors: [Person] = [],
        trailerURL: URL? = nil,
        videoURL: URL? = nil,
        seasons: [Season]? = nil,
        isFeatured: Bool = false,
        country: String? = nil,
        isComingSoon: Bool = false
    ) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterURL = posterURL
        self.backdropURL = backdropURL
        self.rating = rating
        self.voteCount = voteCount
        self.releaseYear = releaseYear
        self.releaseDate = releaseDate
        self.runtimeMinutes = runtimeMinutes
        self.genres = genres
        self.cast = cast
        self.directors = directors
        self.trailerURL = trailerURL
        self.videoURL = videoURL
        self.seasons = seasons
        self.isFeatured = isFeatured
        self.country = country
        self.isComingSoon = isComingSoon
    }
    
    public var primaryGenreName: String? {
        genres.first?.name
    }
    
    public var formattedRuntime: String? {
        guard let runtimeMinutes, runtimeMinutes > 0 else { return nil }
        let hours = runtimeMinutes / 60
        let minutes = runtimeMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
