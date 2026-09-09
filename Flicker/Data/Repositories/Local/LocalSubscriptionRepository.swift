import Foundation

/// Implementation of SubscriptionRepository managing localized mock purchases and persistent storage
public actor LocalSubscriptionRepository: SubscriptionRepository {
    private let userDefaults: UserDefaults
    private let storageKey = "flicker_active_subscription"
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    public func getAvailablePlans() async throws -> [PremiumPackage] {
        return [
            // Monthly Plans
            PremiumPackage(
                id: "plan_standard_monthly",
                name: "Tiêu Chuẩn",
                tier: .standard,
                priceText: "119.000 đ / tháng",
                monthlyEquivalentPrice: "119.000 đ/tháng",
                billingCycle: .monthly,
                features: [
                    "Độ phân giải Full HD 1080p",
                    "Xem đồng thời trên 2 thiết bị",
                    "Tải ngoại tuyến tối đa 20 phim",
                    "Không quảng cáo làm gián đoạn"
                ],
                badge: nil,
                isPopular: false
            ),
            PremiumPackage(
                id: "plan_vip_monthly",
                name: "Flicker VIP Ultra",
                tier: .premium4K,
                priceText: "199.000 đ / tháng",
                monthlyEquivalentPrice: "199.000 đ/tháng",
                billingCycle: .monthly,
                features: [
                    "Độ phân giải 4K Ultra HD đỉnh cao",
                    "Âm thanh vòm Dolby Atmos sống động",
                    "Xem đồng thời trên 4 thiết bị",
                    "Tải ngoại tuyến không giới hạn",
                    "Xem trước các phim chiếu rạp độc quyền",
                    "Huy hiệu thành viên VIP hoàng kim"
                ],
                badge: "PHỔ BIẾN NHẤT",
                isPopular: true
            ),
            
            // Yearly Plans
            PremiumPackage(
                id: "plan_standard_yearly",
                name: "Tiêu Chuẩn (Năm)",
                tier: .standard,
                priceText: "1.140.000 đ / năm",
                monthlyEquivalentPrice: "95.000 đ/tháng",
                billingCycle: .yearly,
                features: [
                    "Tiết kiệm 20% so với gói tháng",
                    "Độ phân giải Full HD 1080p",
                    "Xem đồng thời trên 2 thiết bị",
                    "Tải ngoại tuyến tối đa 20 phim",
                    "Không quảng cáo"
                ],
                badge: "TIẾT KIỆM 20%",
                isPopular: false
            ),
            PremiumPackage(
                id: "plan_vip_yearly",
                name: "Flicker VIP Ultra (Năm)",
                tier: .premium4K,
                priceText: "1.890.000 đ / năm",
                monthlyEquivalentPrice: "157.500 đ/tháng",
                billingCycle: .yearly,
                features: [
                    "Tiết kiệm 500.000 đ/năm",
                    "Chất lượng 4K Ultra HD + Dolby Atmos",
                    "Xem đồng thời trên 4 thiết bị",
                    "Tải ngoại tuyến không giới hạn",
                    "Đặc quyền xem trước suất chiếu sớm",
                    "Hỗ trợ kỹ thuật VIP 24/7"
                ],
                badge: "SIÊU TIẾT KIỆM",
                isPopular: true
            )
        ]
    }
    
    public func getCurrentSubscription() async throws -> UserSubscription {
        if let data = userDefaults.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode(UserSubscription.self, from: data) {
            return saved
        }
        return UserSubscription(
            tier: .free,
            isActive: false,
            planId: nil,
            startDate: nil,
            expiresDate: nil,
            isAutoRenewing: false
        )
    }
    
    public func purchase(package: PremiumPackage) async throws -> UserSubscription {
        // Simulate real store network latency
        try await Task.sleep(nanoseconds: 800_000_000)
        
        let now = Date()
        let calendar = Calendar.current
        let expires = package.billingCycle == .yearly
            ? calendar.date(byAdding: .year, value: 1, to: now)
            : calendar.date(byAdding: .month, value: 1, to: now)
        
        let newSubscription = UserSubscription(
            tier: package.tier,
            isActive: true,
            planId: package.id,
            startDate: now,
            expiresDate: expires,
            isAutoRenewing: true
        )
        
        if let encoded = try? JSONEncoder().encode(newSubscription) {
            userDefaults.set(encoded, forKey: storageKey)
        }
        
        return newSubscription
    }
    
    public func restorePurchases() async throws -> UserSubscription {
        try await Task.sleep(nanoseconds: 600_000_000)
        return try await getCurrentSubscription()
    }
    
    public func cancelSubscription() async throws -> UserSubscription {
        let current = try await getCurrentSubscription()
        guard current.isActive else { return current }
        
        let updated = UserSubscription(
            id: current.id,
            tier: current.tier,
            isActive: current.isActive,
            planId: current.planId,
            startDate: current.startDate,
            expiresDate: current.expiresDate,
            isAutoRenewing: false
        )
        
        if let encoded = try? JSONEncoder().encode(updated) {
            userDefaults.set(encoded, forKey: storageKey)
        }
        
        return updated
    }
    
    public func checkEntitlement(_ entitlement: Entitlement) async throws -> Bool {
        let current = try await getCurrentSubscription()
        guard current.isActive else { return false }
        
        switch current.tier {
        case .premium4K:
            return true // VIP Ultra has access to everything
        case .standard:
            switch entitlement {
            case .adFree:
                return true
            case .ultraHDPlayback, .unlimitedDownloads, .earlyAccess, .dolbyAudio:
                return false
            }
        case .free:
            return false
        }
    }
}
