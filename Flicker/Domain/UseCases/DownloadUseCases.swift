import Foundation

/// Use case to fetch all offline downloads.
public final class GetDownloadsUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> [DownloadItem] {
        try await repository.getDownloads()
    }
}

/// Use case to check download status of a specific movie.
public final class GetMovieDownloadStatusUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(movieId: String) async throws -> DownloadItem? {
        try await repository.getDownload(movieId: movieId)
    }
}

/// Use case to start a new movie download.
public final class StartDownloadUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(movie: Movie, quality: DownloadQuality) async throws -> DownloadItem {
        try await repository.startDownload(movie: movie, quality: quality)
    }
}

/// Use case to pause an active download.
public final class PauseDownloadUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(id: String) async throws {
        try await repository.pauseDownload(id: id)
    }
}

/// Use case to resume a paused download.
public final class ResumeDownloadUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(id: String) async throws {
        try await repository.resumeDownload(id: id)
    }
}

/// Use case to cancel an in-flight download.
public final class CancelDownloadUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(id: String) async throws {
        try await repository.cancelDownload(id: id)
    }
}

/// Use case to delete a downloaded title.
public final class DeleteDownloadUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute(id: String) async throws {
        try await repository.deleteDownload(id: id)
    }
}

/// Use case to delete all downloads and purge storage.
public final class DeleteAllDownloadsUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute() async throws {
        try await repository.deleteAllDownloads()
    }
}

/// Use case to get device and Flicker storage breakdown.
public final class GetStorageUsageUseCase: Sendable {
    private let repository: DownloadRepository
    
    public init(repository: DownloadRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> StorageBreakdown {
        try await repository.getStorageUsage()
    }
}
