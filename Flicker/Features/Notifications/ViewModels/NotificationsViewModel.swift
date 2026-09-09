import Foundation
import SwiftUI

/// View model managing user notifications, unread counters, preferences, and local scheduling.
@Observable
@MainActor
public final class NotificationsViewModel {
    // MARK: - State
    public private(set) var state: NotificationState = .idle
    public private(set) var unreadCount: Int = 0
    public var filterUnreadOnly: Bool = false {
        didSet {
            publishLoadedState()
        }
    }
    public var preferences: NotificationPreferences = NotificationPreferences()
    public var isPreferencesSheetPresented: Bool = false
    
    // MARK: - Private
    private var allNotifications: [FlickerNotification] = []
    private let repository: NotificationRepository
    private let getNotificationsUseCase: GetNotificationsUseCase
    private let markReadUseCase: MarkNotificationReadUseCase
    private let markAllReadUseCase: MarkAllNotificationsReadUseCase
    private let deleteUseCase: DeleteNotificationUseCase
    private let clearAllUseCase: ClearAllNotificationsUseCase
    private let getPreferencesUseCase: GetNotificationPreferencesUseCase
    private let updatePreferencesUseCase: UpdateNotificationPreferencesUseCase
    private let scheduleNotificationUseCase: ScheduleNotificationUseCase
    
    // MARK: - Init
    public init(repository: NotificationRepository? = nil) {
        let resolvedRepo = repository ?? AppContainer.shared.notificationRepository
        self.repository = resolvedRepo
        self.getNotificationsUseCase = GetNotificationsUseCase(repository: resolvedRepo)
        self.markReadUseCase = MarkNotificationReadUseCase(repository: resolvedRepo)
        self.markAllReadUseCase = MarkAllNotificationsReadUseCase(repository: resolvedRepo)
        self.deleteUseCase = DeleteNotificationUseCase(repository: resolvedRepo)
        self.clearAllUseCase = ClearAllNotificationsUseCase(repository: resolvedRepo)
        self.getPreferencesUseCase = GetNotificationPreferencesUseCase(repository: resolvedRepo)
        self.updatePreferencesUseCase = UpdateNotificationPreferencesUseCase(repository: resolvedRepo)
        self.scheduleNotificationUseCase = ScheduleNotificationUseCase(repository: resolvedRepo)
    }
    
    // MARK: - Actions
    
    public func loadNotifications() async {
        state = .loading
        do {
            self.allNotifications = try await getNotificationsUseCase.execute()
            self.preferences = try await getPreferencesUseCase.execute()
            updateUnreadCount()
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to load notifications: \(error.localizedDescription)")
            state = .error(error.localizedDescription)
        }
    }
    
    public func markAsRead(notification: FlickerNotification) async {
        guard !notification.isRead else { return }
        do {
            try await markReadUseCase.execute(notificationId: notification.id)
            if let index = allNotifications.firstIndex(where: { $0.id == notification.id }) {
                allNotifications[index].isRead = true
            }
            updateUnreadCount()
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to mark notification read: \(error.localizedDescription)")
        }
    }
    
    public func markAllAsRead() async {
        do {
            try await markAllReadUseCase.execute()
            for i in 0..<allNotifications.count {
                allNotifications[i].isRead = true
            }
            updateUnreadCount()
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to mark all notifications read: \(error.localizedDescription)")
        }
    }
    
    public func deleteNotification(notification: FlickerNotification) async {
        do {
            try await deleteUseCase.execute(notificationId: notification.id)
            allNotifications.removeAll { $0.id == notification.id }
            updateUnreadCount()
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to delete notification: \(error.localizedDescription)")
        }
    }
    
    public func clearAll() async {
        do {
            try await clearAllUseCase.execute()
            allNotifications.removeAll()
            updateUnreadCount()
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to clear all notifications: \(error.localizedDescription)")
        }
    }
    
    public func savePreferences(_ newPreferences: NotificationPreferences) async {
        do {
            try await updatePreferencesUseCase.execute(newPreferences)
            self.preferences = newPreferences
            self.isPreferencesSheetPresented = false
        } catch {
            AppLogger.ui.error("Failed to save notification preferences: \(error.localizedDescription)")
        }
    }
    
    public func requestAuthorization() async -> Bool {
        return (try? await repository.requestAuthorization()) ?? false
    }
    
    public func scheduleDemoAlert() async {
        let demo = FlickerNotification(
            id: UUID().uuidString,
            type: .watchlistRelease,
            title: "Watchlist Alert: Dune Part Two",
            message: "Now streaming with immersive 4K HDR and spatial audio.",
            targetMovieId: "m_dune2",
            createdAt: Date(),
            isRead: false
        )
        try? await scheduleNotificationUseCase.execute(notification: demo, delaySeconds: 2)
        await loadNotifications()
    }
    
    // MARK: - Helpers
    
    private func updateUnreadCount() {
        self.unreadCount = allNotifications.filter { !$0.isRead }.count
    }
    
    private func publishLoadedState() {
        let list = filterUnreadOnly ? allNotifications.filter { !$0.isRead } : allNotifications
        if list.isEmpty {
            state = .empty
        } else {
            state = .loaded(notifications: list, unreadCount: unreadCount)
        }
    }
}
