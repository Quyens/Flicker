import Foundation
import UserNotifications

/// Swift Concurrency Actor handling local notification storage and Apple UNUserNotificationCenter integration.
public actor LocalNotificationRepository: NotificationRepository {
    private let userDefaults: UserDefaults
    private static let notificationsKey = "flicker_notifications_v1"
    private static let preferencesKey = "flicker_notification_prefs_v1"
    
    private var notifications: [FlickerNotification] = []
    private var preferences: NotificationPreferences = NotificationPreferences()
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        let (loadedNotifications, loadedPrefs) = Self.loadInitialData(
            userDefaults: userDefaults,
            notificationsKey: Self.notificationsKey,
            preferencesKey: Self.preferencesKey
        )
        self.preferences = loadedPrefs
        if loadedNotifications.isEmpty {
            let sample = Self.makeSampleNotifications()
            self.notifications = sample
            if let data = try? JSONEncoder().encode(sample) {
                userDefaults.set(data, forKey: Self.notificationsKey)
            }
        } else {
            self.notifications = loadedNotifications
        }
    }
    
    // MARK: - NotificationRepository Protocol
    
    public func getNotifications() async throws -> [FlickerNotification] {
        return notifications.sorted { $0.createdAt > $1.createdAt }
    }
    
    public func markAsRead(notificationId: String) async throws {
        if let index = notifications.firstIndex(where: { $0.id == notificationId }) {
            notifications[index].isRead = true
            persistStorage()
        }
    }
    
    public func markAllAsRead() async throws {
        for i in 0..<notifications.count {
            notifications[i].isRead = true
        }
        persistStorage()
    }
    
    public func deleteNotification(notificationId: String) async throws {
        notifications.removeAll { $0.id == notificationId }
        persistStorage()
    }
    
    public func clearAllNotifications() async throws {
        notifications.removeAll()
        persistStorage()
    }
    
    public func getPreferences() async throws -> NotificationPreferences {
        return preferences
    }
    
    public func updatePreferences(_ preferences: NotificationPreferences) async throws {
        self.preferences = preferences
        persistPreferences()
        AppLogger.ui.info("Updated notification preferences")
    }
    
    public func requestAuthorization() async throws -> Bool {
        do {
            let center = UNUserNotificationCenter.current()
            let granted = try await center.requestAuthorization(options: [.alert, .badge, .sound])
            AppLogger.ui.info("User notification authorization granted: \(granted)")
            return granted
        } catch {
            AppLogger.ui.error("Failed to request notification permission: \(error.localizedDescription)")
            return false
        }
    }
    
    public func scheduleLocalNotification(notification: FlickerNotification, delaySeconds: TimeInterval) async throws {
        // Verify user preference allows this notification type
        guard isAllowedByPreferences(type: notification.type) else {
            AppLogger.ui.info("Skipping notification \(notification.title) due to user preferences.")
            return
        }
        
        let content = UNMutableNotificationContent()
        content.title = notification.title
        content.body = notification.message
        content.sound = .default
        if let movieId = notification.targetMovieId {
            content.userInfo = ["movieId": movieId]
        }
        
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: max(1, delaySeconds),
            repeats: false
        )
        
        let request = UNNotificationRequest(
            identifier: notification.id,
            content: content,
            trigger: trigger
        )
        
        do {
            try await UNUserNotificationCenter.current().add(request)
            // Also store in our in-app notification center
            self.notifications.insert(notification, at: 0)
            persistStorage()
            AppLogger.ui.info("Scheduled local notification: \(notification.title)")
        } catch {
            AppLogger.ui.error("Failed to schedule local notification: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Helpers
    
    private func isAllowedByPreferences(type: FlickerNotificationType) -> Bool {
        switch type {
        case .newMovie: return preferences.newMovies
        case .newEpisode: return preferences.newEpisodes
        case .watchlistRelease: return preferences.watchlistReleases
        case .continueWatchingReminder: return preferences.continueWatchingReminders
        case .system: return true
        }
    }
    
    private static func loadInitialData(
        userDefaults: UserDefaults,
        notificationsKey: String,
        preferencesKey: String
    ) -> ([FlickerNotification], NotificationPreferences) {
        var notifs: [FlickerNotification] = []
        var prefs = NotificationPreferences()
        
        if let data = userDefaults.data(forKey: notificationsKey) {
            do {
                notifs = try JSONDecoder().decode([FlickerNotification].self, from: data)
            } catch {
                AppLogger.database.error("Failed to decode notifications: \(error.localizedDescription)")
            }
        }
        
        if let prefData = userDefaults.data(forKey: preferencesKey) {
            do {
                prefs = try JSONDecoder().decode(NotificationPreferences.self, from: prefData)
            } catch {
                AppLogger.database.error("Failed to decode notification preferences: \(error.localizedDescription)")
            }
        }
        
        return (notifs, prefs)
    }
    
    private func persistStorage() {
        do {
            let data = try JSONEncoder().encode(notifications)
            userDefaults.set(data, forKey: Self.notificationsKey)
        } catch {
            AppLogger.database.error("Failed to save notifications: \(error.localizedDescription)")
        }
    }
    
    private func persistPreferences() {
        do {
            let data = try JSONEncoder().encode(preferences)
            userDefaults.set(data, forKey: Self.preferencesKey)
        } catch {
            AppLogger.database.error("Failed to save notification preferences: \(error.localizedDescription)")
        }
    }
    
    private static func makeSampleNotifications() -> [FlickerNotification] {
        return [
            FlickerNotification(
                id: "notif_1",
                type: .newMovie,
                title: "Dune: Part Two is Streaming Now",
                message: "Denis Villeneuve's epic continuation is now available in 4K Dolby Atmos and Vision.",
                targetMovieId: "m_dune2",
                thumbnailURL: URL(string: "https://image.tmdb.org/t/p/w500/1pdfLvkbY9ohJlCjQH2CZjjYVvJ.jpg"),
                createdAt: Date().addingTimeInterval(-3600 * 2),
                isRead: false
            ),
            FlickerNotification(
                id: "notif_2",
                type: .watchlistRelease,
                title: "Watchlist Alert: Oppenheimer",
                message: "A title on your watchlist is ready to stream. Dive into Christopher Nolan's masterwork tonight.",
                targetMovieId: "m_oppenheimer",
                thumbnailURL: URL(string: "https://image.tmdb.org/t/p/w500/8Gxv8gSFCU0XGDykEGv7zR1n2ua.jpg"),
                createdAt: Date().addingTimeInterval(-3600 * 18),
                isRead: false
            ),
            FlickerNotification(
                id: "notif_3",
                type: .continueWatchingReminder,
                title: "Resume Interstellar",
                message: "You paused at 46:40. Tap to resume your voyage through the wormhole.",
                targetMovieId: "m_interstellar",
                thumbnailURL: URL(string: "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg"),
                createdAt: Date().addingTimeInterval(-86400 * 2),
                isRead: true
            ),
            FlickerNotification(
                id: "notif_4",
                type: .newMovie,
                title: "Cinematic Arrival: Parasite",
                message: "Bong Joon-ho's historic Academy Award & Palme d'Or winner has landed on Flicker.",
                targetMovieId: "m_parasite",
                thumbnailURL: URL(string: "https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg"),
                createdAt: Date().addingTimeInterval(-86400 * 4),
                isRead: true
            )
        ]
    }
}
