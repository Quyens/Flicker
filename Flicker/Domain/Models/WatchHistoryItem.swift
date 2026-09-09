import Foundation

/// Domain model representing a movie or episode's playback progress for Continue Watching.
public struct WatchHistoryItem: Identifiable, Hashable, Sendable, Codable {
    public var id: String { movieId }
    public let movieId: String
    public let movie: Movie
    public let positionSeconds: Double
    public let totalDurationSeconds: Double
    public let lastWatchedDate: Date
    
    public init(
        movieId: String,
        movie: Movie,
        positionSeconds: Double,
        totalDurationSeconds: Double,
        lastWatchedDate: Date = Date()
    ) {
        self.movieId = movieId
        self.movie = movie
        self.positionSeconds = positionSeconds
        self.totalDurationSeconds = totalDurationSeconds
        self.lastWatchedDate = lastWatchedDate
    }
    
    public var progressPercentage: Double {
        guard totalDurationSeconds > 0 else { return 0.0 }
        return min(max(positionSeconds / totalDurationSeconds, 0.0), 1.0)
    }
    
    public var remainingSeconds: Double {
        max(totalDurationSeconds - positionSeconds, 0.0)
    }
    
    public var formattedRemainingTime: String {
        let remainingMinutes = Int(remainingSeconds) / 60
        if remainingMinutes >= 60 {
            let hours = remainingMinutes / 60
            let mins = remainingMinutes % 60
            return "\(hours)h \(mins)m left"
        } else {
            return "\(remainingMinutes)m left"
        }
    }
}
