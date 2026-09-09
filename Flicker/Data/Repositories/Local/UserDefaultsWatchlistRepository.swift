import Foundation

/// Persistent local storage implementation of WatchlistRepository using UserDefaults and JSON serialization (ROADMAP Phase 8).
public actor UserDefaultsWatchlistRepository: WatchlistRepository {
    private let userDefaults: UserDefaults
    private let storageKey: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.flicker.watchlist.items"
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
    }
    
    public func getWatchlistItems() async throws -> [WatchlistItem] {
        guard let data = userDefaults.data(forKey: storageKey) else {
            return []
        }
        do {
            return try decoder.decode([WatchlistItem].self, from: data)
        } catch {
            AppLogger.general.error("Failed to decode Watchlist items: \(error.localizedDescription)")
            return []
        }
    }
    
    public func getWatchlist() async throws -> [Movie] {
        let items = try await getWatchlistItems()
        return items.map { $0.movie }
    }
    
    public func addToWatchlist(movie: Movie) async throws {
        var items = try await getWatchlistItems()
        
        // Prevent duplicate entries
        if let existingIndex = items.firstIndex(where: { $0.movie.id == movie.id }) {
            items.remove(at: existingIndex)
        }
        
        // Insert newly added item at top
        let newItem = WatchlistItem(movie: movie, addedAt: Date())
        items.insert(newItem, at: 0)
        
        try persist(items: items)
        AppLogger.general.info("Added movie '\(movie.title)' to Watchlist. Total items: \(items.count)")
    }
    
    public func removeFromWatchlist(movieId: String) async throws {
        var items = try await getWatchlistItems()
        items.removeAll { $0.movie.id == movieId }
        try persist(items: items)
        AppLogger.general.info("Removed movie ID '\(movieId)' from Watchlist. Remaining: \(items.count)")
    }
    
    public func isInWatchlist(movieId: String) async throws -> Bool {
        let items = try await getWatchlistItems()
        return items.contains { $0.movie.id == movieId }
    }
    
    private func persist(items: [WatchlistItem]) throws {
        let data = try encoder.encode(items)
        userDefaults.set(data, forKey: storageKey)
    }
}
