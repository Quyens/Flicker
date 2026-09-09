import Foundation

/// Represents an audio/subtitles track in the media container.
public struct SubtitleTrack: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let language: String
    public let isDefault: Bool
    
    public init(id: String, name: String, language: String, isDefault: Bool = false) {
        self.id = id
        self.name = name
        self.language = language
        self.isDefault = isDefault
    }
    
    public static let off = SubtitleTrack(id: "off", name: "Off", language: "off", isDefault: true)
}

/// Represents a video stream resolution/bitrate quality option.
public struct VideoQuality: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let bitrate: Int?
    
    public init(id: String, name: String, bitrate: Int? = nil) {
        self.id = id
        self.name = name
        self.bitrate = bitrate
    }
    
    public static let auto = VideoQuality(id: "auto", name: "Auto")
    public static let fullHD = VideoQuality(id: "1080p", name: "1080p (FHD)", bitrate: 5_000_000)
    public static let hd = VideoQuality(id: "720p", name: "720p (HD)", bitrate: 2_500_000)
    public static let sd = VideoQuality(id: "480p", name: "480p (SD)", bitrate: 1_000_000)
    
    public static let standardOptions: [VideoQuality] = [.auto, .fullHD, .hd, .sd]
}
