import SwiftUI
import Observation

/// ViewModel managing user profile metadata, statistics, and logout actions (ROADMAP Phase 10).
@Observable
@MainActor
public final class ProfileViewModel {
    public private(set) var currentUser: User?
    public private(set) var watchlistCount: Int = 0
    public private(set) var historyCount: Int = 0
    public var isEditProfilePresented: Bool = false
    public var showLogoutAlert: Bool = false
    
    private let getCurrentUserUseCase: GetCurrentUserUseCase
    private let logoutUseCase: LogoutUseCase
    private let updateProfileUseCase: UpdateProfileUseCase
    private let watchlistRepository: WatchlistRepository
    private let historyRepository: HistoryRepository
    private let userRepository: UserRepository
    
    public init(
        getCurrentUserUseCase: GetCurrentUserUseCase? = nil,
        logoutUseCase: LogoutUseCase? = nil,
        updateProfileUseCase: UpdateProfileUseCase? = nil,
        watchlistRepository: WatchlistRepository? = nil,
        historyRepository: HistoryRepository? = nil,
        userRepository: UserRepository? = nil
    ) {
        let userRepo = userRepository ?? AppContainer.shared.userRepository
        self.getCurrentUserUseCase = getCurrentUserUseCase ?? DefaultGetCurrentUserUseCase(userRepository: userRepo)
        self.logoutUseCase = logoutUseCase ?? DefaultLogoutUseCase(userRepository: userRepo)
        self.updateProfileUseCase = updateProfileUseCase ?? DefaultUpdateProfileUseCase(userRepository: userRepo)
        self.watchlistRepository = watchlistRepository ?? AppContainer.shared.watchlistRepository
        self.historyRepository = historyRepository ?? AppContainer.shared.historyRepository
        self.userRepository = userRepo
    }
    
    /// Loads profile data along with saved watchlist and history statistics.
    public func loadProfile() async {
        do {
            self.currentUser = try await getCurrentUserUseCase.execute()
            
            let watchlistItems = try await watchlistRepository.getWatchlist()
            self.watchlistCount = watchlistItems.count
            
            let historyItems = try await historyRepository.getHistory()
            self.historyCount = historyItems.count
        } catch {
            AppLogger.general.error("Failed to load profile: \(error.localizedDescription)")
        }
    }
    
    /// Updates user display name and avatar.
    public func updateProfile(name: String, avatarURL: URL?) async {
        do {
            let updated = try await updateProfileUseCase.execute(name: name, avatarURL: avatarURL)
            self.currentUser = updated
            AppLogger.general.info("Profile updated for '\(updated.name)'.")
        } catch {
            AppLogger.general.error("Failed to update profile: \(error.localizedDescription)")
        }
    }
    
    /// Updates subscription tier.
    public func updateSubscriptionPlan(_ plan: SubscriptionPlan) async {
        do {
            let updated = try await userRepository.updateSubscriptionPlan(plan: plan)
            self.currentUser = updated
        } catch {
            AppLogger.general.error("Failed to update plan: \(error.localizedDescription)")
        }
    }
    
    /// Logs out current user.
    public func logout() async {
        do {
            try await logoutUseCase.execute()
            self.currentUser = nil
            AppLogger.general.info("User logged out.")
        } catch {
            AppLogger.general.error("Failed to logout: \(error.localizedDescription)")
        }
    }
}
