import Foundation
import Observation

/// MainActor ViewModel managing paywall state, plan selection, checkout simulation, and restores
@Observable
@MainActor
public final class PremiumPaywallViewModel {
    public private(set) var state: PremiumPaywallState = .idle
    public var selectedBillingCycle: BillingCycle = .monthly
    public var selectedPackage: PremiumPackage?
    public private(set) var availablePackages: [PremiumPackage] = []
    public private(set) var currentSubscription: UserSubscription = UserSubscription()
    
    private let getPlansUseCase: GetSubscriptionPlansUseCase
    private let getCurrentSubscriptionUseCase: GetCurrentSubscriptionUseCase
    private let purchaseSubscriptionUseCase: PurchaseSubscriptionUseCase
    private let restorePurchasesUseCase: RestorePurchasesUseCase
    
    public init(
        subscriptionRepository: SubscriptionRepository? = nil
    ) {
        let repo = subscriptionRepository ?? AppContainer.shared.subscriptionRepository
        self.getPlansUseCase = GetSubscriptionPlansUseCase(repository: repo)
        self.getCurrentSubscriptionUseCase = GetCurrentSubscriptionUseCase(repository: repo)
        self.purchaseSubscriptionUseCase = PurchaseSubscriptionUseCase(repository: repo)
        self.restorePurchasesUseCase = RestorePurchasesUseCase(repository: repo)
    }
    
    /// Loads packages and user status
    public func loadData() async {
        state = .loading
        do {
            async let plansFetch = getPlansUseCase.execute()
            async let currentFetch = getCurrentSubscriptionUseCase.execute()
            
            let packages = try await plansFetch
            let current = try await currentFetch
            
            self.availablePackages = packages
            self.currentSubscription = current
            
            // Default selected package is popular one for current cycle
            let filtered = packages.filter { $0.billingCycle == selectedBillingCycle }
            self.selectedPackage = filtered.first { $0.isPopular } ?? filtered.first
            
            state = .loaded(packages: packages, current: current)
        } catch {
            state = .error(message: error.localizedDescription)
        }
    }
    
    /// Switches billing frequency (Monthly / Yearly)
    public func switchBillingCycle(to cycle: BillingCycle) {
        selectedBillingCycle = cycle
        let filtered = availablePackages.filter { $0.billingCycle == cycle }
        selectedPackage = filtered.first { $0.isPopular } ?? filtered.first
        if case .loaded = state {
            state = .loaded(packages: availablePackages, current: currentSubscription)
        }
    }
    
    /// Selects a specific package
    public func selectPackage(_ package: PremiumPackage) {
        self.selectedPackage = package
    }
    
    /// Current packages filtered by selected billing cycle
    public var currentCyclePackages: [PremiumPackage] {
        availablePackages.filter { $0.billingCycle == selectedBillingCycle }
    }
    
    /// Purchases selected package
    public func purchaseSelectedPackage() async {
        guard let package = selectedPackage else { return }
        state = .purchasing(packageId: package.id)
        do {
            let updated = try await purchaseSubscriptionUseCase.execute(package: package)
            self.currentSubscription = updated
            state = .success(message: "Chúc mừng bạn đã nâng cấp thành công gói \(package.name)!")
            
            // Track Subscription Conversion event (Phase 17)
            AnalyticsService.shared.track(
                type: .subscriptionConversion,
                title: "Subscription Purchased",
                subtitle: "\(package.name) - \(package.billingCycle.title)",
                parameters: [
                    "package_id": package.id,
                    "tier": package.tier.rawValue,
                    "cycle": package.billingCycle.rawValue
                ]
            )
        } catch {
            state = .error(message: "Giao dịch không thành công: \(error.localizedDescription)")
        }
    }
    
    /// Restores previous purchases
    public func restorePurchases() async {
        state = .restoring
        do {
            let restored = try await restorePurchasesUseCase.execute()
            self.currentSubscription = restored
            if restored.isActive {
                state = .success(message: "Đã khôi phục thành công quyền lợi gói \(restored.tier.displayName)!")
            } else {
                state = .error(message: "Không tìm thấy giao dịch hợp lệ nào trước đây.")
            }
        } catch {
            state = .error(message: "Không thể khôi phục giao dịch: \(error.localizedDescription)")
        }
    }
}
