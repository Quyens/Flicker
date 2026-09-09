import Foundation

/// Progress and time metrics for the video playback session.
public struct PlaybackProgress: Equatable, Sendable {
    public let currentTime: Double
    public let duration: Double
    public let bufferedTime: Double
    
    public init(
        currentTime: Double = 0.0,
        duration: Double = 0.0,
        bufferedTime: Double = 0.0
    ) {
        self.currentTime = currentTime
        self.duration = duration
        self.bufferedTime = bufferedTime
    }
    
    public var progressPercentage: Double {
        guard duration > 0 else { return 0.0 }
        return min(max(currentTime / duration, 0.0), 1.0)
    }
    
    public var isCompleted: Bool {
        progressPercentage >= 0.95
    }
    
    public var formattedCurrentTime: String {
        Self.formatTime(seconds: currentTime)
    }
    
    public var formattedDuration: String {
        Self.formatTime(seconds: duration)
    }
    
    public var formattedRemainingTime: String {
        let remaining = max(duration - currentTime, 0.0)
        return "-\(Self.formatTime(seconds: remaining))"
    }
    
    public static func formatTime(seconds: Double) -> String {
        guard !seconds.isNaN && !seconds.isInfinite && seconds >= 0 else { return "00:00" }
        let totalSeconds = Int(seconds)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let secs = totalSeconds % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, secs)
        } else {
            return String(format: "%02d:%02d", minutes, secs)
        }
    }
}
