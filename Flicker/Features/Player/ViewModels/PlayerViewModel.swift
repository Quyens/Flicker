import SwiftUI
import Observation

/// ViewModel managing player user interactions, auto-hide controls timer, and resume position persistence.
@Observable
@MainActor
public final class PlayerViewModel {
    public let movieId: String
    public let playerManager: PlayerManager
    
    public private(set) var movie: Movie?
    public var isControlsVisible: Bool = true
    public var showTrackSelectionSheet: Bool = false
    public var isSeeking: Bool = false
    public var seekSliderValue: Double = 0.0
    
    private let movieRepository: MovieRepository
    private let historyRepository: HistoryRepository
    private var controlsHideTask: Task<Void, Never>?
    private var progressSaveTimer: Task<Void, Never>?
    
    public init(
        movieId: String,
        playerManager: PlayerManager? = nil,
        movieRepository: MovieRepository? = nil,
        historyRepository: HistoryRepository? = nil
    ) {
        self.movieId = movieId
        self.playerManager = playerManager ?? PlayerManager()
        self.movieRepository = movieRepository ?? AppContainer.shared.movieRepository
        self.historyRepository = historyRepository ?? AppContainer.shared.historyRepository
    }
    
    private var lifecycleObservers: [NSObjectProtocol] = []
    
    /// Initializes video session, checks resume position, and begins playback.
    public func startSession() async {
        do {
            let fetchedMovie = try await movieRepository.getMovieDetail(id: movieId)
            self.movie = fetchedMovie
            
            // Check previous playback progress for resume (ROADMAP Resume Position)
            let existingProgress = try await historyRepository.getProgress(movieId: movieId)
            let resumeSeconds = existingProgress?.positionSeconds ?? 0.0
            
            let streamURL = fetchedMovie.videoURL ?? PlayerConfiguration.fallbackHLSStream
            
            let config = PlayerConfiguration(
                videoURL: streamURL,
                title: fetchedMovie.title,
                initialPositionSeconds: resumeSeconds,
                autoPlay: true
            )
            
            playerManager.load(configuration: config)
            startPeriodicProgressSaving()
            scheduleControlsAutoHide()
            
            // Observe application background and termination to guarantee zero data loss (ROADMAP Phase 20)
            let resignObserver = NotificationCenter.default.addObserver(
                forName: UIApplication.willResignActiveNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    self.playerManager.pause()
                    await self.saveCurrentProgress()
                }
            }
            
            let terminateObserver = NotificationCenter.default.addObserver(
                forName: UIApplication.willTerminateNotification,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                Task { @MainActor [weak self] in
                    await self?.saveCurrentProgress()
                }
            }
            
            lifecycleObservers.append(contentsOf: [resignObserver, terminateObserver])
            
            AppLogger.player.info("Player session initiated for '\(fetchedMovie.title)' (Resuming at \(resumeSeconds)s).")
            
            // Track Movie Played event (Phase 17)
            AnalyticsService.shared.track(
                type: .moviePlayed,
                title: "Played Movie",
                subtitle: fetchedMovie.title,
                parameters: [
                    "movie_id": fetchedMovie.id,
                    "title": fetchedMovie.title,
                    "resume_seconds": String(format: "%.1f", resumeSeconds)
                ]
            )
        } catch {
            AppLogger.player.error("Failed to load movie for player: \(error.localizedDescription)")
        }
    }
    
    /// Ends session, saves final progress, and releases player memory (AGENTS.md Section 18).
    public func endSession() async {
        controlsHideTask?.cancel()
        progressSaveTimer?.cancel()
        
        for observer in lifecycleObservers {
            NotificationCenter.default.removeObserver(observer)
        }
        lifecycleObservers.removeAll()
        
        await saveCurrentProgress()
        playerManager.cleanup()
    }
    
    public func toggleControlsVisibility() {
        withAnimation(.easeInOut(duration: 0.25)) {
            isControlsVisible.toggle()
        }
        if isControlsVisible {
            scheduleControlsAutoHide()
        } else {
            controlsHideTask?.cancel()
        }
    }
    
    public func scheduleControlsAutoHide() {
        controlsHideTask?.cancel()
        controlsHideTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_500_000_000) // 3.5s
            guard !Task.isCancelled, !self.isSeeking, !self.showTrackSelectionSheet else { return }
            withAnimation(.easeInOut(duration: 0.3)) {
                self.isControlsVisible = false
            }
        }
    }
    
    public func onSeekStarted() {
        isSeeking = true
        seekSliderValue = playerManager.progress.currentTime
        controlsHideTask?.cancel()
    }
    
    public func onSeekEnded() {
        playerManager.seek(to: seekSliderValue)
        isSeeking = false
        scheduleControlsAutoHide()
    }
    
    private func startPeriodicProgressSaving() {
        progressSaveTimer?.cancel()
        progressSaveTimer = Task { @MainActor in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 10_000_000_000) // Every 10s
                guard !Task.isCancelled else { break }
                await self.saveCurrentProgress()
            }
        }
    }
    
    public func saveCurrentProgress() async {
        guard let movie, playerManager.progress.duration > 0 else { return }
        let current = playerManager.progress.currentTime
        let total = playerManager.progress.duration
        
        do {
            try await historyRepository.saveProgress(
                movie: movie,
                positionSeconds: current,
                totalDurationSeconds: total
            )
            AppLogger.player.debug("Saved progress for \(movie.id): \(current)/\(total)s")
            
            // Track Playback Completed event if reached end (Phase 17)
            if playerManager.progress.isCompleted {
                AnalyticsService.shared.track(
                    type: .playbackCompleted,
                    title: "Completed Movie Playback",
                    subtitle: movie.title,
                    parameters: ["movie_id": movie.id, "duration": String(format: "%.0f", total)]
                )
            }
        } catch {
            AppLogger.player.error("Failed to save progress for \(movie.id): \(error.localizedDescription)")
        }
    }
}
