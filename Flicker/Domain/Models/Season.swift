import Foundation

/// Domain model representing a television season containing episodes.
public struct Season: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let seasonNumber: Int
    public let title: String
    public let overview: String
    public let episodes: [Episode]
    
    public init(
        id: String,
        seasonNumber: Int,
        title: String,
        overview: String,
        episodes: [Episode] = []
    ) {
        self.id = id
        self.seasonNumber = seasonNumber
        self.title = title
        self.overview = overview
        self.episodes = episodes
    }
}
