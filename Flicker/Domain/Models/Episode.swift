import Foundation

/// Domain model representing a single episode in a series.
public struct Episode: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let seasonNumber: Int
    public let episodeNumber: Int
    public let title: String
    public let overview: String
    public let durationMinutes: Int
    public let stillURL: URL?
    public let videoURL: URL?
    
    public init(
        id: String,
        seasonNumber: Int,
        episodeNumber: Int,
        title: String,
        overview: String,
        durationMinutes: Int,
        stillURL: URL? = nil,
        videoURL: URL? = nil
    ) {
        self.id = id
        self.seasonNumber = seasonNumber
        self.episodeNumber = episodeNumber
        self.title = title
        self.overview = overview
        self.durationMinutes = durationMinutes
        self.stillURL = stillURL
        self.videoURL = videoURL
    }
}
