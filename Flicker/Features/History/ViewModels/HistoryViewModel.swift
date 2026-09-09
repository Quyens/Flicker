import SwiftUI
import Observation

/// ViewModel managing full viewing history, progress tracking, and history clearing (ROADMAP Phase 9).
@Observable
@MainActor
public final class HistoryViewModel {
    public private(set) var state: HistoryState = .idle
    private let historyRepository: HistoryRepository
    
    public init(historyRepository: HistoryRepository? = nil) {
        self.historyRepository = historyRepository ?? AppContainer.shared.historyRepository
    }
    
    /// Loads complete viewing history from persistence.
    public func loadHistory() async {
        self.state = .loading
        do {
            let items = try await historyRepository.getHistory()
            if items.isEmpty {
                self.state = .empty
            } else {
                self.state = .loaded(items)
            }
        } catch {
            AppLogger.general.error("Failed to load watch history: \(error.localizedDescription)")
            self.state = .error(message: error.localizedDescription)
        }
    }
    
    /// Removes a specific movie from history.
    public func removeItem(movieId: String) async {
        do {
            try await historyRepository.removeFromHistory(movieId: movieId)
            if case .loaded(var currentItems) = state {
                currentItems.removeAll { $0.movieId == movieId }
                if currentItems.isEmpty {
                    self.state = .empty
                } else {
                    self.state = .loaded(currentItems)
                }
            }
        } catch {
            AppLogger.general.error("Failed to remove item \(movieId) from history: \(error.localizedDescription)")
        }
    }
    
    /// Clears all stored watch history.
    public func clearAllHistory() async {
        do {
            if let userDefaultsRepo = historyRepository as? UserDefaultsHistoryRepository {
                try await userDefaultsRepo.clearAllHistory()
            }
            self.state = .empty
        } catch {
            AppLogger.general.error("Failed to clear watch history: \(error.localizedDescription)")
        }
    }
}
