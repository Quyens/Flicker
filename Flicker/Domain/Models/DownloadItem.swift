import Foundation

/// Available resolution tiers for offline video downloads.
public enum DownloadQuality: String, CaseIterable, Identifiable, Sendable, Codable {
    case sd720p = "720p (Standard)"
    case hd1080p = "1080p (Full HD)"
    case uhd4k = "4K (Ultra HD)"
    
    public var id: String { rawValue }
    
    public var shortLabel: String {
        switch self {
        case .sd720p: return "720p"
        case .hd1080p: return "1080p"
        case .uhd4k: return "4K UHD"
        }
    }
    
    public var estimatedSizeBytes: Int64 {
        switch self {
        case .sd720p: return 1_250_000_000 // ~1.25 GB
        case .hd1080p: return 2_800_000_000 // ~2.8 GB
        case .uhd4k: return 6_400_000_000 // ~6.4 GB
        }
    }
}

/// Dynamic state machine representing the lifecycle of an offline download.
public enum DownloadStatus: Hashable, Sendable, Codable {
    case queued
    case downloading(progress: Double)
    case paused(progress: Double)
    case completed
    case failed(error: String)
    
    public var isDownloading: Bool {
        if case .downloading = self { return true }
        return false
    }
    
    public var isPaused: Bool {
        if case .paused = self { return true }
        return false
    }
    
    public var isCompleted: Bool {
        if case .completed = self { return true }
        return false
    }
    
    public var progressValue: Double {
        switch self {
        case .queued: return 0.0
        case .downloading(let progress): return progress
        case .paused(let progress): return progress
        case .completed: return 1.0
        case .failed: return 0.0
        }
    }
}

/// Central domain entity representing a downloaded or downloading cinematic title.
public struct DownloadItem: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let movieId: String
    public let movieTitle: String
    public let posterURL: URL?
    public let backdropURL: URL?
    public let quality: DownloadQuality
    public let fileSizeBytes: Int64
    public var downloadedBytes: Int64
    public var localFileURL: URL?
    public var status: DownloadStatus
    public let createdAt: Date
    
    public init(
        id: String = UUID().uuidString,
        movieId: String,
        movieTitle: String,
        posterURL: URL? = nil,
        backdropURL: URL? = nil,
        quality: DownloadQuality = .hd1080p,
        fileSizeBytes: Int64,
        downloadedBytes: Int64 = 0,
        localFileURL: URL? = nil,
        status: DownloadStatus = .queued,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.movieId = movieId
        self.movieTitle = movieTitle
        self.posterURL = posterURL
        self.backdropURL = backdropURL
        self.quality = quality
        self.fileSizeBytes = fileSizeBytes
        self.downloadedBytes = downloadedBytes
        self.localFileURL = localFileURL
        self.status = status
        self.createdAt = createdAt
    }
    
    public var progress: Double {
        if status.isCompleted { return 1.0 }
        guard fileSizeBytes > 0 else { return 0.0 }
        return min(1.0, max(0.0, Double(downloadedBytes) / Double(fileSizeBytes)))
    }
    
    public var formattedFileSize: String {
        ByteCountFormatter.string(fromByteCount: fileSizeBytes, countStyle: .file)
    }
    
    public var formattedDownloadedSize: String {
        ByteCountFormatter.string(fromByteCount: downloadedBytes, countStyle: .file)
    }
}

/// Storage breakdown model for device and application storage calculation.
public struct StorageBreakdown: Equatable, Sendable {
    public let flickerUsedBytes: Int64
    public let deviceAvailableBytes: Int64
    public let deviceTotalBytes: Int64
    
    public init(
        flickerUsedBytes: Int64 = 0,
        deviceAvailableBytes: Int64 = 64_000_000_000,
        deviceTotalBytes: Int64 = 128_000_000_000
    ) {
        self.flickerUsedBytes = flickerUsedBytes
        self.deviceAvailableBytes = deviceAvailableBytes
        self.deviceTotalBytes = deviceTotalBytes
    }
    
    public var formattedFlickerUsage: String {
        ByteCountFormatter.string(fromByteCount: flickerUsedBytes, countStyle: .file)
    }
    
    public var formattedDeviceAvailable: String {
        ByteCountFormatter.string(fromByteCount: deviceAvailableBytes, countStyle: .file)
    }
    
    public var usageRatio: Double {
        guard deviceTotalBytes > 0 else { return 0.0 }
        return min(1.0, max(0.0, Double(flickerUsedBytes) / Double(deviceTotalBytes)))
    }
}
