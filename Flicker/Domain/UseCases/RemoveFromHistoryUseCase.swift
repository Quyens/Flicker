import Foundation

/// Use case removing an item from playback history and Continue Watching (AGENTS.md Section 4 & 5).
public protocol RemoveFromHistoryUseCase: Sendable {
    func execute(movieId: String) async throws
}

public final class DefaultRemoveFromHistoryUseCase: RemoveFromHistoryUseCase, Sendable {
    private let historyRepository: HistoryRepository
    
    public init(historyRepository: HistoryRepository) {
        self.historyRepository = historyRepository
    }
    
    public func execute(movieId: String) async throws {
        try await historyRepository.removeFromHistory(movieId: movieId)
    }
}
