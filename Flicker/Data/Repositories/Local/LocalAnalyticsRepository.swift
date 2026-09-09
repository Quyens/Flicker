import Foundation

/// Thread-safe local storage for privacy-first analytics events using UserDefaults (ROADMAP Phase 17).
public actor LocalAnalyticsRepository: AnalyticsRepository {
    private let userDefaults: UserDefaults
    private let storageKey = "com.flicker.analytics.events"
    private let maxEventsCapacity = 200
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    public func track(event: AnalyticsEvent) async throws {
        var currentEvents = try loadEvents()
        currentEvents.insert(event, at: 0)
        
        // FIFO trim to prevent unbounded storage growth
        if currentEvents.count > maxEventsCapacity {
            currentEvents = Array(currentEvents.prefix(maxEventsCapacity))
        }
        
        try saveEvents(currentEvents)
    }
    
    public func getRecentEvents(limit: Int) async throws -> [AnalyticsEvent] {
        let events = try loadEvents()
        return Array(events.prefix(limit))
    }
    
    public func getInsights() async throws -> AnalyticsInsights {
        let events = try loadEvents()
        
        var moviesOpened = 0
        var moviesPlayed = 0
        var searches = 0
        var downloads = 0
        var watchlistActions = 0
        
        for event in events {
            switch event.type {
            case .movieOpened:
                moviesOpened += 1
            case .moviePlayed:
                moviesPlayed += 1
            case .search:
                searches += 1
            case .downloadAction:
                downloads += 1
            case .watchlistAction:
                watchlistActions += 1
            case .appLaunch, .playbackCompleted, .subscriptionConversion:
                break
            }
        }
        
        return AnalyticsInsights(
            totalMoviesOpened: moviesOpened,
            totalMoviesPlayed: moviesPlayed,
            totalSearches: searches,
            totalDownloads: downloads,
            totalWatchlistActions: watchlistActions,
            recentEventsCount: events.count
        )
    }
    
    public func clearEvents() async throws {
        userDefaults.removeObject(forKey: storageKey)
        AppLogger.analytics.info("[Analytics] All local analytics events cleared by user.")
    }
    
    // MARK: - Private Helpers
    private func loadEvents() throws -> [AnalyticsEvent] {
        guard let data = userDefaults.data(forKey: storageKey) else {
            return []
        }
        return try JSONDecoder().decode([AnalyticsEvent].self, from: data)
    }
    
    private func saveEvents(_ events: [AnalyticsEvent]) throws {
        let data = try JSONEncoder().encode(events)
        userDefaults.set(data, forKey: storageKey)
    }
}
