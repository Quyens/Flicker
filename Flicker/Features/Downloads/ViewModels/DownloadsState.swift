import Foundation

/// Explicit UI state for Offline Downloads feature (AGENTS.md Section 9).
public enum DownloadsState: Equatable, Sendable {
    case idle
    case loading
    case loaded(downloads: [DownloadItem], storage: StorageBreakdown)
    case empty(storage: StorageBreakdown)
    case error(String)
}
