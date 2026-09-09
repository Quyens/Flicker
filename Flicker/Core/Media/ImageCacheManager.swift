import UIKit
import CryptoKit

private actor ImageTaskDeduplicator {
    private var inFlightTasks: [URL: Task<UIImage, Error>] = [:]
    
    func getInFlight(for url: URL) -> Task<UIImage, Error>? {
        inFlightTasks[url]
    }
    
    func setInFlight(_ task: Task<UIImage, Error>, for url: URL) {
        inFlightTasks[url] = task
    }
    
    func removeInFlight(for url: URL) {
        inFlightTasks.removeValue(forKey: url)
    }
}

/// Thread-safe image caching manager providing two-tier (Memory + Disk) caching and download deduplication (AGENTS.md Section 12 & ROADMAP Phase 18).
public final class ImageCacheManager: @unchecked Sendable {
    public static let shared = ImageCacheManager()
    
    // Tier 1: In-Memory Cache with cost and count limits
    private let memoryCache: NSCache<NSURL, UIImage> = {
        let cache = NSCache<NSURL, UIImage>()
        cache.countLimit = 120 // Up to 120 movie posters/backdrops in memory
        cache.totalCostLimit = 60 * 1024 * 1024 // 60 MB maximum memory
        return cache
    }()
    
    // Tier 2: Disk Cache in application caches directory
    private let diskCacheDirectory: URL
    private let fileManager = FileManager.default
    
    // Request Deduplication
    private let deduplicator = ImageTaskDeduplicator()
    
    private init() {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        self.diskCacheDirectory = paths[0].appendingPathComponent("FlickerImageCache", isDirectory: true)
        
        try? fileManager.createDirectory(at: diskCacheDirectory, withIntermediateDirectories: true)
        
        // Listen to system memory warnings to purge memory cache
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(clearMemoryCache),
            name: UIApplication.didReceiveMemoryWarningNotification,
            object: nil
        )
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc public func clearMemoryCache() {
        memoryCache.removeAllObjects()
        AppLogger.general.info("[ImageCache] Purged in-memory image cache due to memory warning.")
    }
    
    /// Clears both memory and disk caches.
    public func clearAllCache() {
        clearMemoryCache()
        try? fileManager.removeItem(at: diskCacheDirectory)
        try? fileManager.createDirectory(at: diskCacheDirectory, withIntermediateDirectories: true)
        AppLogger.general.info("[ImageCache] Fully wiped image cache.")
    }
    
    /// Loads an image using Memory -> Disk -> Network sequence with deduplication.
    public func loadImage(from url: URL) async throws -> UIImage {
        let nsURL = url as NSURL
        
        // 1. Check Memory Cache
        if let memoryImage = memoryCache.object(forKey: nsURL) {
            return memoryImage
        }
        
        // 2. Check Disk Cache
        let diskURL = diskFileURL(for: url)
        if let diskData = try? Data(contentsOf: diskURL),
           let diskImage = UIImage(data: diskData) {
            let cost = Int(diskImage.size.width * diskImage.size.height * 4)
            memoryCache.setObject(diskImage, forKey: nsURL, cost: cost)
            return diskImage
        }
        
        // 3. Network Fetch with Deduplication
        if let existingTask = await deduplicator.getInFlight(for: url) {
            return try await existingTask.value
        }
        
        let downloadTask = Task<UIImage, Error> {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode),
                  let downloadedImage = UIImage(data: data) else {
                throw URLError(.badServerResponse)
            }
            
            // Save to memory cache
            let cost = Int(downloadedImage.size.width * downloadedImage.size.height * 4)
            self.memoryCache.setObject(downloadedImage, forKey: nsURL, cost: cost)
            
            // Save to disk cache asynchronously
            Task.detached(priority: .utility) { [weak self] in
                guard let self else { return }
                try? data.write(to: self.diskFileURL(for: url), options: .atomic)
            }
            
            return downloadedImage
        }
        
        await deduplicator.setInFlight(downloadTask, for: url)
        
        defer {
            Task {
                await deduplicator.removeInFlight(for: url)
            }
        }
        
        return try await downloadTask.value
    }
    
    // MARK: - Private Disk Helpers
    private func diskFileURL(for url: URL) -> URL {
        let hash = Insecure.MD5.hash(data: Data(url.absoluteString.utf8))
        let filename = hash.map { String(format: "%02hhx", $0) }.joined() + ".img"
        return diskCacheDirectory.appendingPathComponent(filename)
    }
}
