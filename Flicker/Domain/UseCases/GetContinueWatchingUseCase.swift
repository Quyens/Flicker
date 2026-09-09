import Foundation

/// Use case retrieving actively watched movies suitable for Continue Watching carousel (AGENTS.md Section 4 & 5).
public protocol GetContinueWatchingUseCase: Sendable {
    func execute() async throws -> [WatchHistoryItem]
}

public final class DefaultGetContinueWatchingUseCase: GetContinueWatchingUseCase, Sendable {
    private let historyRepository: HistoryRepository
    
    public init(historyRepository: HistoryRepository) {
        self.historyRepository = historyRepository
    }
    
    public func execute() async throws -> [WatchHistoryItem] {
        let history = try await historyRepository.getHistory()
        // Filter titles where playback has started but is not practically finished (> 95%)
        return history.filter { item in
            item.progressPercentage >= 0.01 && item.progressPercentage <= 0.95
        }
    }
}
