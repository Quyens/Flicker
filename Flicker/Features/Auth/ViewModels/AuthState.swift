import Foundation

/// Explicit UI state representations for authentication screens (AGENTS.md Section 9).
public enum AuthState: Equatable {
    case idle
    case submitting
    case authenticated(User)
    case error(message: String)
}
