import Foundation

/// Defines central runtime environment and app metadata.
public struct AppConfiguration: Sendable {
    public static let shared = AppConfiguration()
    
    public let appName: String = "Flicker"
    public let appVersion: String = "1.0.0"
    public let buildNumber: String = "1"
    public let bundleIdentifier: String = "com.flicker.app"
    
    public enum Environment: String, Sendable {
        case development
        case staging
        case production
    }
    
    public let currentEnvironment: Environment
    public let apiBaseURL: URL
    
    public init(
        environment: Environment = .development,
        apiBaseURL: URL = URL(string: "https://api.themoviedb.org/3")!
    ) {
        self.currentEnvironment = environment
        self.apiBaseURL = apiBaseURL
    }
    
    /// Securely retrieves optional movie API token from environment variable if available (AGENTS.md Section 19).
    public var apiAccessToken: String? {
        ProcessInfo.processInfo.environment["FLICKER_API_KEY"]
    }
}
