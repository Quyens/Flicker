import Foundation

/// Swift Concurrency Actor handling persistent storage of download metadata and managing the download lifecycle.
public actor LocalDownloadRepository: DownloadRepository {
    private let userDefaults: UserDefaults
    private let storageKey = "flicker_downloads_v1"
    private var downloads: [DownloadItem] = []
    private let downloadManager: DownloadManager
    
    public init(
        userDefaults: UserDefaults = .standard,
        downloadManager: DownloadManager = .shared
    ) {
        self.userDefaults = userDefaults
        self.downloadManager = downloadManager
        loadStorage()
        if downloads.isEmpty {
            seedSampleDownload()
        }
    }
    
    // MARK: - DownloadRepository Protocol
    
    public func getDownloads() async throws -> [DownloadItem] {
        return downloads.sorted { $0.createdAt > $1.createdAt }
    }
    
    public func getDownload(movieId: String) async throws -> DownloadItem? {
        return downloads.first { $0.movieId == movieId }
    }
    
    public func startDownload(movie: Movie, quality: DownloadQuality) async throws -> DownloadItem {
        // Check if already downloading or completed
        if let existing = downloads.first(where: { $0.movieId == movie.id }) {
            if existing.status.isCompleted {
                return existing
            }
        }
        
        let newItem = DownloadItem(
            id: UUID().uuidString,
            movieId: movie.id,
            movieTitle: movie.title,
            posterURL: movie.posterURL,
            backdropURL: movie.backdropURL,
            quality: quality,
            fileSizeBytes: quality.estimatedSizeBytes,
            downloadedBytes: 0,
            status: .downloading(progress: 0.0),
            createdAt: Date()
        )
        
        // Remove old entry for this movie if any
        downloads.removeAll { $0.movieId == movie.id }
        downloads.insert(newItem, at: 0)
        persistStorage()
        
        // Trigger download process
        await triggerDownloadTask(for: newItem)
        
        // Track Download event (Phase 17)
        AnalyticsService.shared.track(
            type: .downloadAction,
            title: "Started Offline Download",
            subtitle: "\(movie.title) (\(quality.rawValue))",
            parameters: ["movie_id": movie.id, "quality": quality.rawValue]
        )
        
        return newItem
    }
    
    public func pauseDownload(id: String) async throws {
        guard let index = downloads.firstIndex(where: { $0.id == id }) else { return }
        var item = downloads[index]
        await downloadManager.pauseDownload(id: id)
        item.status = .paused(progress: item.progress)
        downloads[index] = item
        persistStorage()
    }
    
    public func resumeDownload(id: String) async throws {
        guard let index = downloads.firstIndex(where: { $0.id == id }) else { return }
        var item = downloads[index]
        item.status = .downloading(progress: item.progress)
        downloads[index] = item
        persistStorage()
        await triggerDownloadTask(for: item)
    }
    
    public func cancelDownload(id: String) async throws {
        await downloadManager.cancelDownload(id: id)
        downloads.removeAll { $0.id == id }
        persistStorage()
    }
    
    public func deleteDownload(id: String) async throws {
        await downloadManager.deleteFile(forId: id)
        downloads.removeAll { $0.id == id }
        persistStorage()
    }
    
    public func deleteAllDownloads() async throws {
        await downloadManager.deleteAllFiles()
        downloads.removeAll()
        persistStorage()
    }
    
    public func getStorageUsage() async throws -> StorageBreakdown {
        let flickerUsed = downloads.reduce(Int64(0)) { $0 + $1.downloadedBytes }
        
        // Query real disk capacity if possible
        var availableBytes: Int64 = 64_000_000_000
        var totalBytes: Int64 = 128_000_000_000
        
        if let attrs = try? FileManager.default.attributesOfFileSystem(forPath: NSHomeDirectory()) {
            if let free = attrs[.systemFreeSize] as? Int64 {
                availableBytes = free
            }
            if let total = attrs[.systemSize] as? Int64 {
                totalBytes = total
            }
        }
        
        return StorageBreakdown(
            flickerUsedBytes: flickerUsed,
            deviceAvailableBytes: availableBytes,
            deviceTotalBytes: totalBytes
        )
    }
    
    // MARK: - Task Orchestration
    
    private func triggerDownloadTask(for item: DownloadItem) async {
        let itemId = item.id
        await downloadManager.startDownload(
            item: item,
            onProgress: { [weak self] progress, bytes in
                guard let self else { return }
                Task {
                    await self.updateProgress(id: itemId, progress: progress, downloadedBytes: bytes)
                }
            },
            onComplete: { [weak self] localURL in
                guard let self else { return }
                Task {
                    await self.completeDownload(id: itemId, localURL: localURL)
                }
            },
            onError: { [weak self] error in
                guard let self else { return }
                Task {
                    await self.failDownload(id: itemId, error: error)
                }
            }
        )
    }
    
    private func updateProgress(id: String, progress: Double, downloadedBytes: Int64) {
        guard let index = downloads.firstIndex(where: { $0.id == id }) else { return }
        var item = downloads[index]
        item.downloadedBytes = downloadedBytes
        item.status = .downloading(progress: progress)
        downloads[index] = item
        persistStorage()
    }
    
    private func completeDownload(id: String, localURL: URL) {
        guard let index = downloads.firstIndex(where: { $0.id == id }) else { return }
        var item = downloads[index]
        item.downloadedBytes = item.fileSizeBytes
        item.status = .completed
        item.localFileURL = localURL
        downloads[index] = item
        persistStorage()
        AppLogger.ui.info("Completed download for '\(item.movieTitle)'")
    }
    
    private func failDownload(id: String, error: String) {
        guard let index = downloads.firstIndex(where: { $0.id == id }) else { return }
        var item = downloads[index]
        item.status = .failed(error: error)
        downloads[index] = item
        persistStorage()
    }
    
    // MARK: - Persistence
    
    private func loadStorage() {
        if let data = userDefaults.data(forKey: storageKey) {
            do {
                self.downloads = try JSONDecoder().decode([DownloadItem].self, from: data)
            } catch {
                AppLogger.database.error("Failed to decode downloads: \(error.localizedDescription)")
            }
        }
    }
    
    private func persistStorage() {
        do {
            let data = try JSONEncoder().encode(downloads)
            userDefaults.set(data, forKey: storageKey)
        } catch {
            AppLogger.database.error("Failed to persist downloads: \(error.localizedDescription)")
        }
    }
    
    private func seedSampleDownload() {
        let sample = DownloadItem(
            id: "dl_dune2_completed",
            movieId: "m_dune2",
            movieTitle: "Dune: Part Two",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/xOMo8BRK7PfcJv9JCnx7s5200SV.jpg"),
            quality: .hd1080p,
            fileSizeBytes: 2_800_000_000,
            downloadedBytes: 2_800_000_000,
            localFileURL: URL(fileURLWithPath: "/tmp/dune2_offline.mp4"),
            status: .completed,
            createdAt: Date().addingTimeInterval(-86400)
        )
        self.downloads = [sample]
        persistStorage()
    }
}
