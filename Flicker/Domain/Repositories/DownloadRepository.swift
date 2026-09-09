import Foundation

/// Repository protocol abstracting offline downloads and storage management (AGENTS.md Section 5).
public protocol DownloadRepository: Sendable {
    /// Retrieves all downloaded or currently downloading titles.
    func getDownloads() async throws -> [DownloadItem]
    
    /// Retrieves current download item for a specific movie if present.
    func getDownload(movieId: String) async throws -> DownloadItem?
    
    /// Enqueues and starts downloading a movie with requested quality.
    func startDownload(movie: Movie, quality: DownloadQuality) async throws -> DownloadItem
    
    /// Pauses an active download task.
    func pauseDownload(id: String) async throws
    
    /// Resumes a paused download task.
    func resumeDownload(id: String) async throws
    
    /// Cancels and removes an ongoing download task.
    func cancelDownload(id: String) async throws
    
    /// Deletes a completed or failed download file and metadata.
    func deleteDownload(id: String) async throws
    
    /// Deletes all downloaded items and purges offline files.
    func deleteAllDownloads() async throws
    
    /// Computes storage usage by Flicker downloads and total device storage.
    func getStorageUsage() async throws -> StorageBreakdown
}
