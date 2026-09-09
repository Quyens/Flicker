import SwiftUI
import Observation

/// Centralized programmatic navigation router managing the navigation path.
@Observable
@MainActor
public final class NavigationRouter {
    public var path = NavigationPath()
    
    public init() {}
    
    /// Navigate forward to a new route.
    public func navigate(to route: AppRoute) {
        path.append(route)
        AppLogger.ui.debug("Navigated to route: \(String(describing: route))")
    }
    
    /// Pop back by one level.
    public func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
        AppLogger.ui.debug("Popped route")
    }
    
    /// Pop all the way back to root.
    public func popToRoot() {
        guard !path.isEmpty else { return }
        path.removeLast(path.count)
        AppLogger.ui.debug("Popped to root")
    }
}
