import Foundation
import SwiftUI

/// View model orchestrating offline video downloads, pause/resume lifecycle, and storage calculation.
@Observable
@MainActor
public final class DownloadsViewModel {
    // MARK: - State
    public private(set) var state: DownloadsState = .idle
    public var isDeleteAllAlertPresented: Bool = false
    
    // MARK: - Private
    private var allDownloads: [DownloadItem] = []
    private var currentStorage: StorageBreakdown = StorageBreakdown()
    private var pollingTask: Task<Void, Never>?
    
    private let repository: DownloadRepository
    private let getDownloadsUseCase: GetDownloadsUseCase
    private let startDownloadUseCase: StartDownloadUseCase
    private let pauseDownloadUseCase: PauseDownloadUseCase
    private let resumeDownloadUseCase: ResumeDownloadUseCase
    private let cancelDownloadUseCase: CancelDownloadUseCase
    private let deleteDownloadUseCase: DeleteDownloadUseCase
    private let deleteAllDownloadsUseCase: DeleteAllDownloadsUseCase
    private let getStorageUsageUseCase: GetStorageUsageUseCase
    
    // MARK: - Init
    public init(repository: DownloadRepository? = nil) {
        let resolvedRepo = repository ?? AppContainer.shared.downloadRepository
        self.repository = resolvedRepo
        self.getDownloadsUseCase = GetDownloadsUseCase(repository: resolvedRepo)
        self.startDownloadUseCase = StartDownloadUseCase(repository: resolvedRepo)
        self.pauseDownloadUseCase = PauseDownloadUseCase(repository: resolvedRepo)
        self.resumeDownloadUseCase = ResumeDownloadUseCase(repository: resolvedRepo)
        self.cancelDownloadUseCase = CancelDownloadUseCase(repository: resolvedRepo)
        self.deleteDownloadUseCase = DeleteDownloadUseCase(repository: resolvedRepo)
        self.deleteAllDownloadsUseCase = DeleteAllDownloadsUseCase(repository: resolvedRepo)
        self.getStorageUsageUseCase = GetStorageUsageUseCase(repository: resolvedRepo)
    }
    
    // MARK: - Actions
    
    public func loadDownloads() async {
        state = .loading
        await refreshData()
        startPollingIfActiveDownloads()
    }
    
    public func startDownload(movie: Movie, quality: DownloadQuality) async {
        do {
            _ = try await startDownloadUseCase.execute(movie: movie, quality: quality)
            await refreshData()
            startPollingIfActiveDownloads()
        } catch {
            AppLogger.ui.error("Failed to start download: \(error.localizedDescription)")
        }
    }
    
    public func pauseDownload(id: String) async {
        do {
            try await pauseDownloadUseCase.execute(id: id)
            await refreshData()
        } catch {
            AppLogger.ui.error("Failed to pause download: \(error.localizedDescription)")
        }
    }
    
    public func resumeDownload(id: String) async {
        do {
            try await resumeDownloadUseCase.execute(id: id)
            await refreshData()
            startPollingIfActiveDownloads()
        } catch {
            AppLogger.ui.error("Failed to resume download: \(error.localizedDescription)")
        }
    }
    
    public func deleteDownload(id: String) async {
        do {
            try await deleteDownloadUseCase.execute(id: id)
            await refreshData()
        } catch {
            AppLogger.ui.error("Failed to delete download: \(error.localizedDescription)")
        }
    }
    
    public func deleteAllDownloads() async {
        do {
            try await deleteAllDownloadsUseCase.execute()
            await refreshData()
        } catch {
            AppLogger.ui.error("Failed to delete all downloads: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Internal Helpers
    
    private func refreshData() async {
        do {
            self.allDownloads = try await getDownloadsUseCase.execute()
            self.currentStorage = try await getStorageUsageUseCase.execute()
            
            if allDownloads.isEmpty {
                state = .empty(storage: currentStorage)
            } else {
                state = .loaded(downloads: allDownloads, storage: currentStorage)
            }
        } catch {
            AppLogger.ui.error("Failed to fetch downloads data: \(error.localizedDescription)")
            state = .error(error.localizedDescription)
        }
    }
    
    private func startPollingIfActiveDownloads() {
        let hasActive = allDownloads.contains { $0.status.isDownloading }
        guard hasActive else {
            pollingTask?.cancel()
            pollingTask = nil
            return
        }
        
        guard pollingTask == nil else { return }
        
        pollingTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 700_000_000) // 700ms
                guard let self else { break }
                await self.refreshData()
                let stillActive = self.allDownloads.contains { $0.status.isDownloading }
                if !stillActive {
                    break
                }
            }
        }
    }
}
