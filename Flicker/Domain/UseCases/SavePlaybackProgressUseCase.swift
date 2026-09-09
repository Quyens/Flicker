import Foundation

/// Use case saving or updating playback progress for a movie (AGENTS.md Section 4 & 5).
public protocol SavePlaybackProgressUseCase: Sendable {
    func execute(movie: Movie, positionSeconds: Double, totalDurationSeconds: Double) async throws
}

public final class DefaultSavePlaybackProgressUseCase: SavePlaybackProgressUseCase, Sendable {
    private let historyRepository: HistoryRepository
    
    public init(historyRepository: HistoryRepository) {
        self.historyRepository = historyRepository
    }
    
    public func execute(movie: Movie, positionSeconds: Double, totalDurationSeconds: Double) async throws {
        try await historyRepository.saveProgress(
            movie: movie,
            positionSeconds: positionSeconds,
            totalDurationSeconds: totalDurationSeconds
        )
    }
}
