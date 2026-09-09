import AVFoundation
import AVKit
import Observation

/// Central controller isolating AVPlayer operations and playback lifecycle (AGENTS.md Section 13).
@Observable
@MainActor
public final class PlayerManager: NSObject {
    public private(set) var state: PlayerState = .idle
    public private(set) var progress: PlaybackProgress = PlaybackProgress()
    public private(set) var availableSubtitles: [SubtitleTrack] = [.off]
    public var selectedSubtitle: SubtitleTrack = .off
    public private(set) var availableQualities: [VideoQuality] = VideoQuality.standardOptions
    public var selectedQuality: VideoQuality = .auto
    
    public private(set) var player: AVPlayer?
    private var timeObserverToken: Any?
    private var itemStatusObservation: NSKeyValueObservation?
    private var itemBufferObservation: NSKeyValueObservation?
    private var currentConfig: PlayerConfiguration?
    
    public override init() {
        super.init()
    }
    
    /// Loads and prepares a video stream for playback.
    public func load(configuration: PlayerConfiguration) {
        // Clean up previous item if exists
        cleanup()
        
        self.currentConfig = configuration
        self.state = .loading
        AppLogger.player.info("PlayerManager: Loading media '\(configuration.title)' from \(configuration.videoURL.absoluteString)")
        
        let asset = AVURLAsset(url: configuration.videoURL)
        let playerItem = AVPlayerItem(asset: asset)
        
        let newPlayer = AVPlayer(playerItem: playerItem)
        newPlayer.automaticallyWaitsToMinimizeStalling = true
        self.player = newPlayer
        
        setupItemObservers(for: playerItem, initialPosition: configuration.initialPositionSeconds, autoPlay: configuration.autoPlay)
        setupTimeObserver(for: newPlayer)
    }
    
    public func play() {
        guard let player else { return }
        player.play()
        state = .playing
        AppLogger.player.debug("PlayerManager: Play invoked.")
    }
    
    public func pause() {
        guard let player else { return }
        player.pause()
        state = .paused
        AppLogger.player.debug("PlayerManager: Pause invoked.")
    }
    
    public func togglePlayPause() {
        if state == .playing {
            pause()
        } else {
            play()
        }
    }
    
    public func seek(to seconds: Double) {
        guard let player else { return }
        let clampedSeconds = max(0, min(seconds, progress.duration))
        let targetCMTime = CMTime(seconds: clampedSeconds, preferredTimescale: 600)
        
        player.seek(to: targetCMTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.progress = PlaybackProgress(
                    currentTime: clampedSeconds,
                    duration: self.progress.duration,
                    bufferedTime: self.progress.bufferedTime
                )
            }
        }
        AppLogger.player.debug("PlayerManager: Seek to \(clampedSeconds)s")
    }
    
    public func seekRelative(seconds: Double) {
        seek(to: progress.currentTime + seconds)
    }
    
    public func selectSubtitle(_ track: SubtitleTrack) {
        self.selectedSubtitle = track
        AppLogger.player.info("PlayerManager: Selected subtitle: \(track.name)")
    }
    
    public func selectQuality(_ quality: VideoQuality) {
        self.selectedQuality = quality
        if let playerItem = player?.currentItem, let bitrate = quality.bitrate {
            playerItem.preferredPeakBitRate = Double(bitrate)
        } else {
            player?.currentItem?.preferredPeakBitRate = 0 // Auto
        }
        AppLogger.player.info("PlayerManager: Selected quality: \(quality.name)")
    }
    
    /// Cleans up observers, pauses player, and frees memory (AGENTS.md Section 18).
    public func cleanup() {
        AppLogger.player.info("PlayerManager: Cleaning up media resources.")
        if let timeObserverToken, let player {
            player.removeTimeObserver(timeObserverToken)
            self.timeObserverToken = nil
        }
        
        itemStatusObservation?.invalidate()
        itemStatusObservation = nil
        
        itemBufferObservation?.invalidate()
        itemBufferObservation = nil
        
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
        
        NotificationCenter.default.removeObserver(self, name: .AVPlayerItemDidPlayToEndTime, object: nil)
        
        state = .idle
        progress = PlaybackProgress()
    }
    
    // MARK: - Private Observers Setup
    private func setupItemObservers(for item: AVPlayerItem, initialPosition: Double, autoPlay: Bool) {
        // Observe status (ready to play or failed)
        itemStatusObservation = item.observe(\.status, options: [.new]) { [weak self] playerItem, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                switch playerItem.status {
                case .readyToPlay:
                    let durationSeconds = playerItem.duration.seconds
                    let validDuration = durationSeconds.isNaN || durationSeconds.isInfinite ? 0.0 : durationSeconds
                    
                    self.progress = PlaybackProgress(
                        currentTime: 0.0,
                        duration: validDuration,
                        bufferedTime: 0.0
                    )
                    
                    // Resume position if specified
                    if initialPosition > 0 && initialPosition < validDuration {
                        self.seek(to: initialPosition)
                    }
                    
                    if autoPlay {
                        self.play()
                    } else {
                        self.state = .paused
                    }
                    
                case .failed:
                    let errorMsg = playerItem.error?.localizedDescription ?? "Playback initialization failed."
                    self.state = .failed(error: errorMsg)
                    AppLogger.player.error("PlayerManager: Playback failed: \(errorMsg)")
                    
                default:
                    break
                }
            }
        }
        
        // Observe buffering
        itemBufferObservation = item.observe(\.isPlaybackLikelyToKeepUp, options: [.new]) { [weak self] playerItem, _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if !playerItem.isPlaybackLikelyToKeepUp && self.state == .playing {
                    self.state = .buffering
                } else if playerItem.isPlaybackLikelyToKeepUp && self.state == .buffering {
                    self.state = .playing
                }
            }
        }
        
        // Listen to playback end notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handlePlaybackDidEnd),
            name: .AVPlayerItemDidPlayToEndTime,
            object: item
        )
    }
    
    private func setupTimeObserver(for player: AVPlayer) {
        let interval = CMTime(seconds: 0.5, preferredTimescale: 600)
        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let current = time.seconds
                guard !current.isNaN && !current.isInfinite else { return }
                
                let duration = self.player?.currentItem?.duration.seconds ?? self.progress.duration
                let validDuration = duration.isNaN || duration.isInfinite ? self.progress.duration : duration
                
                self.progress = PlaybackProgress(
                    currentTime: current,
                    duration: validDuration,
                    bufferedTime: self.calculateBufferedDuration()
                )
            }
        }
    }
    
    private func calculateBufferedDuration() -> Double {
        guard let timeRanges = player?.currentItem?.loadedTimeRanges,
              let firstRange = timeRanges.first?.timeRangeValue else { return 0.0 }
        return firstRange.start.seconds + firstRange.duration.seconds
    }
    
    @objc private func handlePlaybackDidEnd() {
        Task { @MainActor in
            self.state = .ended
            AppLogger.player.info("PlayerManager: Playback reached end.")
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}
