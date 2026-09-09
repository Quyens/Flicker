import Foundation

/// Defines subscription tier levels for monetization
public enum SubscriptionTier: String, Codable, Sendable, CaseIterable {
    case free = "Free"
    case standard = "Standard"
    case premium4K = "Flicker VIP Ultra"
    
    public var displayName: String {
        switch self {
        case .free:
            return "Miễn phí"
        case .standard:
            return "Gói Tiêu chuẩn"
        case .premium4K:
            return "Flicker VIP Ultra"
        }
    }
}

/// Billing cycle frequency for subscriptions
public enum BillingCycle: String, Codable, Sendable {
    case monthly = "monthly"
    case yearly = "yearly"
    
    public var title: String {
        switch self {
        case .monthly:
            return "Hàng tháng"
        case .yearly:
            return "Hàng năm (Tiết kiệm 20%)"
        }
    }
}

/// Represents an available subscription package in the app
public struct PremiumPackage: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let name: String
    public let tier: SubscriptionTier
    public let priceText: String
    public let monthlyEquivalentPrice: String?
    public let billingCycle: BillingCycle
    public let features: [String]
    public let badge: String?
    public let isPopular: Bool
    
    public init(
        id: String,
        name: String,
        tier: SubscriptionTier,
        priceText: String,
        monthlyEquivalentPrice: String? = nil,
        billingCycle: BillingCycle,
        features: [String],
        badge: String? = nil,
        isPopular: Bool = false
    ) {
        self.id = id
        self.name = name
        self.tier = tier
        self.priceText = priceText
        self.monthlyEquivalentPrice = monthlyEquivalentPrice
        self.billingCycle = billingCycle
        self.features = features
        self.badge = badge
        self.isPopular = isPopular
    }
}

/// Represents current active subscription state of the user
public struct UserSubscription: Equatable, Sendable, Codable {
    public let id: String
    public let tier: SubscriptionTier
    public let isActive: Bool
    public let planId: String?
    public let startDate: Date?
    public let expiresDate: Date?
    public let isAutoRenewing: Bool
    
    public init(
        id: String = UUID().uuidString,
        tier: SubscriptionTier = .free,
        isActive: Bool = false,
        planId: String? = nil,
        startDate: Date? = nil,
        expiresDate: Date? = nil,
        isAutoRenewing: Bool = false
    ) {
        self.id = id
        self.tier = tier
        self.isActive = isActive
        self.planId = planId
        self.startDate = startDate
        self.expiresDate = expiresDate
        self.isAutoRenewing = isAutoRenewing
    }
    
    public var isVIP: Bool {
        isActive && tier == .premium4K
    }
}

/// Entitlements granting access to gated app features
public enum Entitlement: String, Sendable {
    case ultraHDPlayback
    case unlimitedDownloads
    case earlyAccess
    case adFree
    case dolbyAudio
}
