import Foundation

/// Local persistence implementation of SearchHistoryRepository using UserDefaults (ROADMAP Phase 7).
public actor UserDefaultsSearchHistoryRepository: SearchHistoryRepository {
    private let userDefaults: UserDefaults
    private let storageKey: String
    private let maxHistoryCount: Int
    
    public init(
        userDefaults: UserDefaults = .standard,
        storageKey: String = "com.flicker.search.history",
        maxHistoryCount: Int = 15
    ) {
        self.userDefaults = userDefaults
        self.storageKey = storageKey
        self.maxHistoryCount = maxHistoryCount
    }
    
    public func getRecentSearches() async -> [String] {
        return userDefaults.stringArray(forKey: storageKey) ?? []
    }
    
    public func addSearch(query: String) async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        
        var current = userDefaults.stringArray(forKey: storageKey) ?? []
        // Remove existing occurrence to promote to top
        current.removeAll { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        current.insert(trimmed, at: 0)
        
        if current.count > maxHistoryCount {
            current = Array(current.prefix(maxHistoryCount))
        }
        
        userDefaults.set(current, forKey: storageKey)
    }
    
    public func removeSearch(query: String) async {
        var current = userDefaults.stringArray(forKey: storageKey) ?? []
        current.removeAll { $0.caseInsensitiveCompare(query) == .orderedSame }
        userDefaults.set(current, forKey: storageKey)
    }
    
    public func clearAll() async {
        userDefaults.removeObject(forKey: storageKey)
    }
}
