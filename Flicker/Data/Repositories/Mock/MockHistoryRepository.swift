import Foundation

/// Thread-safe in-memory mock implementation of HistoryRepository managing playback resume progress.
public actor MockHistoryRepository: HistoryRepository {
    private var history: [String: WatchHistoryItem] = [:]
    
    public init(initialItems: [WatchHistoryItem] = MockData.sampleHistory) {
        for item in initialItems {
            history[item.movieId] = item
        }
    }
    
    public func getHistory() async throws -> [WatchHistoryItem] {
        history.values.sorted { $0.lastWatchedDate > $1.lastWatchedDate }
    }
    
    public func saveProgress(
        movie: Movie,
        positionSeconds: Double,
        totalDurationSeconds: Double
    ) async throws {
        let item = WatchHistoryItem(
            movieId: movie.id,
            movie: movie,
            positionSeconds: positionSeconds,
            totalDurationSeconds: totalDurationSeconds,
            lastWatchedDate: Date()
        )
        history[movie.id] = item
    }
    
    public func getProgress(movieId: String) async throws -> WatchHistoryItem? {
        history[movieId]
    }
    
    public func removeFromHistory(movieId: String) async throws {
        history.removeValue(forKey: movieId)
    }
}
