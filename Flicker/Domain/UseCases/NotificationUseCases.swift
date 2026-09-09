import Foundation

/// Use case to fetch all notifications.
public final class GetNotificationsUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> [FlickerNotification] {
        try await repository.getNotifications()
    }
}

/// Use case to mark a single notification as read.
public final class MarkNotificationReadUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute(notificationId: String) async throws {
        try await repository.markAsRead(notificationId: notificationId)
    }
}

/// Use case to mark all notifications as read.
public final class MarkAllNotificationsReadUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws {
        try await repository.markAllAsRead()
    }
}

/// Use case to delete a notification.
public final class DeleteNotificationUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute(notificationId: String) async throws {
        try await repository.deleteNotification(notificationId: notificationId)
    }
}

/// Use case to clear all notifications.
public final class ClearAllNotificationsUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws {
        try await repository.clearAllNotifications()
    }
}

/// Use case to get notification preferences.
public final class GetNotificationPreferencesUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> NotificationPreferences {
        try await repository.getPreferences()
    }
}

/// Use case to update notification preferences.
public final class UpdateNotificationPreferencesUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute(_ preferences: NotificationPreferences) async throws {
        try await repository.updatePreferences(preferences)
    }
}

/// Use case to schedule a local notification.
public final class ScheduleNotificationUseCase: Sendable {
    private let repository: NotificationRepository
    
    public init(repository: NotificationRepository) {
        self.repository = repository
    }
    
    public func execute(notification: FlickerNotification, delaySeconds: TimeInterval) async throws {
        try await repository.scheduleLocalNotification(notification: notification, delaySeconds: delaySeconds)
    }
}
