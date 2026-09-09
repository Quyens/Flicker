import Foundation

/// UseCase to fetch available subscription plans
public struct GetSubscriptionPlansUseCase: Sendable {
    private let repository: SubscriptionRepository
    
    public init(repository: SubscriptionRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> [PremiumPackage] {
        try await repository.getAvailablePlans()
    }
}

/// UseCase to get current user subscription status
public struct GetCurrentSubscriptionUseCase: Sendable {
    private let repository: SubscriptionRepository
    
    public init(repository: SubscriptionRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> UserSubscription {
        try await repository.getCurrentSubscription()
    }
}

/// UseCase to initiate a purchase
public struct PurchaseSubscriptionUseCase: Sendable {
    private let repository: SubscriptionRepository
    
    public init(repository: SubscriptionRepository) {
        self.repository = repository
    }
    
    public func execute(package: PremiumPackage) async throws -> UserSubscription {
        try await repository.purchase(package: package)
    }
}

/// UseCase to restore active purchases
public struct RestorePurchasesUseCase: Sendable {
    private let repository: SubscriptionRepository
    
    public init(repository: SubscriptionRepository) {
        self.repository = repository
    }
    
    public func execute() async throws -> UserSubscription {
        try await repository.restorePurchases()
    }
}

/// UseCase to check gated entitlements
public struct CheckEntitlementUseCase: Sendable {
    private let repository: SubscriptionRepository
    
    public init(repository: SubscriptionRepository) {
        self.repository = repository
    }
    
    public func execute(entitlement: Entitlement) async throws -> Bool {
        try await repository.checkEntitlement(entitlement)
    }
}
