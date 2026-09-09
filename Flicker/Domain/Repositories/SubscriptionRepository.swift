import Foundation

/// Repository protocol abstracting subscription purchasing, entitlements, and account status (AGENTS.md Section 5)
public protocol SubscriptionRepository: Sendable {
    /// Retrieves available monetization plans
    func getAvailablePlans() async throws -> [PremiumPackage]
    
    /// Retrieves current user's subscription status
    func getCurrentSubscription() async throws -> UserSubscription
    
    /// Purchases a subscription package (mock / storekit)
    func purchase(package: PremiumPackage) async throws -> UserSubscription
    
    /// Restores previous active purchases
    func restorePurchases() async throws -> UserSubscription
    
    /// Cancels active subscription
    func cancelSubscription() async throws -> UserSubscription
    
    /// Verifies if user has access to a specific entitlement
    func checkEntitlement(_ entitlement: Entitlement) async throws -> Bool
}
