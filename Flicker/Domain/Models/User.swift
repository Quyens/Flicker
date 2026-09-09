import Foundation

/// Subscription tiers supported by Flicker (ROADMAP Phase 10).
public enum SubscriptionPlan: String, CaseIterable, Identifiable, Hashable, Sendable, Codable {
    case free = "Free Explorer"
    case standard = "Standard HD"
    case premium = "Premium 4K VIP"
    
    public var id: String { rawValue }
    
    public var badgeLabel: String {
        switch self {
        case .free:
            return "FREE"
        case .standard:
            return "HD"
        case .premium:
            return "4K VIP"
        }
    }
}

/// Central domain entity representing an authenticated user account (AGENTS.md Section 5).
public struct User: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public var name: String
    public let email: String
    public var avatarURL: URL?
    public var subscriptionPlan: SubscriptionPlan
    public let joinedDate: Date
    
    public init(
        id: String,
        name: String,
        email: String,
        avatarURL: URL? = nil,
        subscriptionPlan: SubscriptionPlan = .free,
        joinedDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.avatarURL = avatarURL
        self.subscriptionPlan = subscriptionPlan
        self.joinedDate = joinedDate
    }
}
