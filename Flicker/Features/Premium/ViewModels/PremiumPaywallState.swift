import Foundation

/// Explicit UI state for Paywall screen adhering to AGENTS.md Section 9
public enum PremiumPaywallState: Equatable, Sendable {
    case idle
    case loading
    case loaded(packages: [PremiumPackage], current: UserSubscription)
    case purchasing(packageId: String)
    case restoring
    case success(message: String)
    case error(message: String)
}
