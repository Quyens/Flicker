import Foundation

/// Persistent local storage implementation of HistoryRepository using UserDefaults and JSON serialization (ROADMAP Phase 9).
public actor UserDefaultsHistoryRepository: HistoryRepository {
    private let userDefaults: UserDefaults
    private let storageKey: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.flicker.history.items"
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
    }
    
    public func getHistory() async throws -> [WatchHistoryItem] {
        let historyMap = loadHistoryMap()
        return historyMap.values.sorted { $0.lastWatchedDate > $1.lastWatchedDate }
    }
    
    public func saveProgress(
        movie: Movie,
        positionSeconds: Double,
        totalDurationSeconds: Double
    ) async throws {
        var map = loadHistoryMap()
        
        let item = WatchHistoryItem(
            movieId: movie.id,
            movie: movie,
            positionSeconds: positionSeconds,
            totalDurationSeconds: totalDurationSeconds,
            lastWatchedDate: Date()
        )
        map[movie.id] = item
        
        try persist(map: map)
        AppLogger.player.info("Saved history progress for '\(movie.title)' at \(Int(positionSeconds))s/\(Int(totalDurationSeconds))s.")
    }
    
    public func getProgress(movieId: String) async throws -> WatchHistoryItem? {
        let map = loadHistoryMap()
        return map[movieId]
    }
    
    public func removeFromHistory(movieId: String) async throws {
        var map = loadHistoryMap()
        map.removeValue(forKey: movieId)
        try persist(map: map)
        AppLogger.player.info("Removed movie ID '\(movieId)' from watch history.")
    }
    
    public func clearAllHistory() async throws {
        userDefaults.removeObject(forKey: storageKey)
        AppLogger.player.info("Cleared all watch history.")
    }
    
    private func loadHistoryMap() -> [String: WatchHistoryItem] {
        guard let data = userDefaults.data(forKey: storageKey) else {
            // Seed initial realistic sample history on first app launch
            var initialMap: [String: WatchHistoryItem] = [:]
            for item in MockData.sampleHistory {
                initialMap[item.movieId] = item
            }
            if let initialData = try? encoder.encode(initialMap) {
                userDefaults.set(initialData, forKey: storageKey)
            }
            return initialMap
        }
        
        do {
            return try decoder.decode([String: WatchHistoryItem].self, from: data)
        } catch {
            AppLogger.general.error("Failed to decode history map: \(error.localizedDescription)")
            return [:]
        }
    }
    
    private func persist(map: [String: WatchHistoryItem]) throws {
        let data = try encoder.encode(map)
        userDefaults.set(data, forKey: storageKey)
    }
}
