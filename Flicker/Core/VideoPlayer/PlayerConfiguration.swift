import Foundation

/// Configuration options for initiating a playback session.
public struct PlayerConfiguration: Sendable {
    public let videoURL: URL
    public let title: String
    public let initialPositionSeconds: Double
    public let autoPlay: Bool
    
    public init(
        videoURL: URL,
        title: String,
        initialPositionSeconds: Double = 0.0,
        autoPlay: Bool = true
    ) {
        self.videoURL = videoURL
        self.title = title
        self.initialPositionSeconds = initialPositionSeconds
        self.autoPlay = autoPlay
    }
    
    /// Default verified open-source authorized HLS stream for testing and fallback (Apple Big Buck Bunny).
    public static let fallbackHLSStream = URL(
        string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4"
    )!
}
