import Foundation

/// Tab selection for legal and support information
public enum LegalTab: String, CaseIterable, Identifiable, Sendable, Hashable {
    case privacy = "Quyền riêng tư"
    case terms = "Điều khoản"
    case support = "Hỗ trợ"
    case about = "Giới thiệu"
    
    public var id: String { rawValue }
}

/// Centralized typed navigation routes for Flicker as mandated by AGENTS.md (Section 15).
public enum AppRoute: Hashable, Identifiable, Sendable {
    case home
    case search
    case movieDetail(id: String)
    case player(id: String)
    case watchlist
    case history
    case profile
    case accountSettings
    case login
    case register
    case discovery(category: DiscoveryCategory? = nil)
    case personDetail(person: Person)
    case movieReviews(movieId: String, movieTitle: String)
    case notifications
    case downloads
    case recommendations
    case paywall
    case usageInsights
    case legalInformation(tab: LegalTab = .privacy)
    case settings
    case designSystemShowcase
    
    public var id: String {
        switch self {
        case .home:
            return "home"
        case .search:
            return "search"
        case .movieDetail(let id):
            return "movieDetail_\(id)"
        case .player(let id):
            return "player_\(id)"
        case .watchlist:
            return "watchlist"
        case .history:
            return "history"
        case .profile:
            return "profile"
        case .accountSettings:
            return "accountSettings"
        case .login:
            return "login"
        case .register:
            return "register"
        case .discovery(let category):
            return "discovery_\(category?.rawValue ?? "all")"
        case .personDetail(let person):
            return "personDetail_\(person.id)"
        case .movieReviews(let movieId, _):
            return "movieReviews_\(movieId)"
        case .notifications:
            return "notifications"
        case .downloads:
            return "downloads"
        case .recommendations:
            return "recommendations"
        case .paywall:
            return "paywall"
        case .usageInsights:
            return "usageInsights"
        case .legalInformation(let tab):
            return "legalInformation_\(tab.rawValue)"
        case .settings:
            return "settings"
        case .designSystemShowcase:
            return "designSystemShowcase"
        }
    }
}
