import Foundation

/// Repository protocol abstracting viewing history and playback resume progress (AGENTS.md Section 5).
public protocol HistoryRepository: Sendable {
    /// Retrieves full viewing history ordered by most recently watched.
    func getHistory() async throws -> [WatchHistoryItem]
    
    /// Saves or updates the playback progress for a movie.
    func saveProgress(
        movie: Movie,
        positionSeconds: Double,
        totalDurationSeconds: Double
    ) async throws
    
    /// Retrieves existing playback progress for a specific movie.
    func getProgress(movieId: String) async throws -> WatchHistoryItem?
    
    /// Removes a title from viewing history.
    func removeFromHistory(movieId: String) async throws
}
