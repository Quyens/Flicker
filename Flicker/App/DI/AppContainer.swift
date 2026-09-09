import Foundation

/// Dependency Injection Container managing core services and future repositories.
/// Supports testability and swapping between production and mock implementations (AGENTS.md Section 8).
@MainActor
public final class AppContainer {
    public static let shared = AppContainer()
    
    public let configuration: AppConfiguration
    public let router: NavigationRouter
    
    public init(
        configuration: AppConfiguration = .shared,
        router: NavigationRouter? = nil
    ) {
        self.configuration = configuration
        self.router = router ?? NavigationRouter()
    }
}
