import Foundation

/// Concurrency actor managing download execution, progress simulation, and local file storage.
public actor DownloadManager {
    public static let shared = DownloadManager()
    
    private var activeTasks: [String: Task<Void, Never>] = [:]
    private let fileManager = FileManager.default
    
    private var downloadsDirectory: URL {
        let paths = fileManager.urls(for: .documentDirectory, in: .userDomainMask)
        let dir = paths[0].appendingPathComponent("Downloads", isDirectory: true)
        if !fileManager.fileExists(atPath: dir.path) {
            try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }
    
    public init() {}
    
    public func startDownload(
        item: DownloadItem,
        onProgress: @escaping @Sendable (Double, Int64) async -> Void,
        onComplete: @escaping @Sendable (URL) async -> Void,
        onError: @escaping @Sendable (String) async -> Void
    ) {
        // Cancel existing task if any
        activeTasks[item.id]?.cancel()
        
        let targetFile = downloadsDirectory.appendingPathComponent("\(item.id).mp4")
        let totalBytes = item.fileSizeBytes
        var currentBytes = item.downloadedBytes
        
        let task = Task {
            let steps = 15
            let byteIncrement = max(100_000, (totalBytes - currentBytes) / Int64(steps))
            
            for _ in 0..<steps {
                if Task.isCancelled {
                    return
                }
                
                try? await Task.sleep(nanoseconds: 600_000_000) // 600ms per chunk
                
                if Task.isCancelled {
                    return
                }
                
                currentBytes = min(totalBytes, currentBytes + byteIncrement)
                let currentProgress = min(1.0, Double(currentBytes) / Double(totalBytes))
                await onProgress(currentProgress, currentBytes)
            }
            
            // Finalize download
            if !fileManager.fileExists(atPath: targetFile.path) {
                // Write a dummy video container payload so file exists on disk
                let payload = "Flicker Offline Video Container for \(item.movieTitle)".data(using: .utf8) ?? Data()
                fileManager.createFile(atPath: targetFile.path, contents: payload)
            }
            
            await onComplete(targetFile)
            activeTasks.removeValue(forKey: item.id)
        }
        
        activeTasks[item.id] = task
    }
    
    public func pauseDownload(id: String) {
        activeTasks[id]?.cancel()
        activeTasks.removeValue(forKey: id)
    }
    
    public func cancelDownload(id: String) {
        activeTasks[id]?.cancel()
        activeTasks.removeValue(forKey: id)
        let file = downloadsDirectory.appendingPathComponent("\(id).mp4")
        try? fileManager.removeItem(at: file)
    }
    
    public func deleteFile(forId id: String) {
        activeTasks[id]?.cancel()
        activeTasks.removeValue(forKey: id)
        let file = downloadsDirectory.appendingPathComponent("\(id).mp4")
        try? fileManager.removeItem(at: file)
    }
    
    public func deleteAllFiles() {
        for (_, task) in activeTasks {
            task.cancel()
        }
        activeTasks.removeAll()
        try? fileManager.removeItem(at: downloadsDirectory)
    }
}
