import Foundation

/// Repository protocol for managing search keyword history (AGENTS.md Section 5 & ROADMAP Phase 7).
public protocol SearchHistoryRepository: Sendable {
    /// Retrieves previously saved search queries ordered newest first.
    func getRecentSearches() async -> [String]
    
    /// Adds a newly searched query to history.
    func addSearch(query: String) async
    
    /// Removes a specific search term from history.
    func removeSearch(query: String) async
    
    /// Clears all stored search queries.
    func clearAll() async
}
