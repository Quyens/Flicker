import Foundation

/// Explicit playback states for Flicker video player engine (AGENTS.md Section 13).
public enum PlayerState: Equatable, Sendable {
    case idle
    case loading
    case playing
    case paused
    case buffering
    case failed(error: String)
    case ended
    
    public var isPlaying: Bool {
        if case .playing = self { return true }
        return false
    }
}
