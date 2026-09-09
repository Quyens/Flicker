import Foundation

/// Explicit UI state for the Notifications feature (AGENTS.md Section 9).
public enum NotificationState: Equatable, Sendable {
    case idle
    case loading
    case loaded(notifications: [FlickerNotification], unreadCount: Int)
    case empty
    case error(String)
}
