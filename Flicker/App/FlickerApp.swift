import SwiftUI

@main
struct FlickerApp: App {
    @State private var container = AppContainer.shared
    @State private var router: NavigationRouter
    
    init() {
        let initialContainer = AppContainer.shared
        _router = State(initialValue: initialContainer.router)
        AppLogger.general.info("Flicker App launched successfully in \(initialContainer.configuration.currentEnvironment.rawValue) mode.")
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                RootView()
            }
            .environment(router)
            .preferredColorScheme(.dark)
        }
    }
}
