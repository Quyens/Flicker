import Foundation

/// Repository protocol abstracting notification storage, retrieval, and scheduling (AGENTS.md Section 5).
public protocol NotificationRepository: Sendable {
    /// Retrieves all recorded notifications in reverse chronological order.
    func getNotifications() async throws -> [FlickerNotification]
    
    /// Marks a specific notification as read.
    func markAsRead(notificationId: String) async throws
    
    /// Marks all existing notifications as read.
    func markAllAsRead() async throws
    
    /// Deletes a specific notification from local storage.
    func deleteNotification(notificationId: String) async throws
    
    /// Clears all notifications.
    func clearAllNotifications() async throws
    
    /// Retrieves current user preferences for notification channels.
    func getPreferences() async throws -> NotificationPreferences
    
    /// Updates and persists notification preferences.
    func updatePreferences(_ preferences: NotificationPreferences) async throws
    
    /// Requests user authorization from iOS system for alerts and badges.
    func requestAuthorization() async throws -> Bool
    
    /// Schedules a local notification with optional delay.
    func scheduleLocalNotification(notification: FlickerNotification, delaySeconds: TimeInterval) async throws
}
