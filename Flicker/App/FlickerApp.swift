import SwiftUI

@main
struct FlickerApp: App {
    @State private var container = AppContainer.shared
    @State private var router: NavigationRouter
    
    init() {
        let initialContainer = AppContainer.shared
        _router = State(initialValue: initialContainer.router)
        AppLogger.general.info("Flicker App launched successfully in \(initialContainer.configuration.currentEnvironment.rawValue) mode.")
        
        // Track App Launch event (Phase 17)
        AnalyticsService.shared.track(
            type: .appLaunch,
            title: "App Launched",
            subtitle: "Environment: \(initialContainer.configuration.currentEnvironment.rawValue)",
            parameters: ["env": initialContainer.configuration.currentEnvironment.rawValue]
        )
        
        #if DEBUG
        if CommandLine.arguments.contains("-runTests") {
            Task {
                let report = await FlickerTestSuite.runAllTests()
                print("\n==========================================")
                print("FLICKER AUTOMATED TEST SUITE REPORT")
                print("Total: \(report.totalTests) | Passed: \(report.passedTests) | Failed: \(report.failedTests) | Duration: \(String(format: "%.3f", report.duration))s")
                print("==========================================")
                for r in report.results {
                    let mark = r.passed ? "✅ [PASS]" : "❌ [FAIL]"
                    print("\(mark) [\(r.domain)] \(r.name) - \(r.message)")
                }
                print("==========================================\n")
            }
        }
        #endif
    }
    
    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                HomeView()
                    .navigationDestination(for: AppRoute.self) { route in
                        destinationView(for: route)
                    }
            }
            .environment(router)
            .preferredColorScheme(.dark)
        }
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        switch route {
        case .home:
            HomeView()
        case .search:
            SearchView()
        case .movieDetail(let id):
            MovieDetailView(movieId: id)
        case .player(let id):
            PlayerView(movieId: id)
        case .designSystemShowcase:
            DesignSystemShowcaseView()
        case .watchlist:
            WatchlistView()
        case .history:
            WatchHistoryView()
        case .profile:
            ProfileView()
        case .accountSettings:
            AccountSettingsView()
        case .login:
            LoginView()
        case .register:
            RegisterView()
        case .discovery(let category):
            DiscoveryView(initialCategory: category)
        case .personDetail(let person):
            PersonDetailView(person: person)
        case .movieReviews(let movieId, let movieTitle):
            AllReviewsView(movieId: movieId, movieTitle: movieTitle)
        case .notifications:
            NotificationsCenterView()
        case .downloads:
            DownloadsView()
        case .recommendations:
            RecommendationsView()
        case .paywall:
            PaywallView()
        case .usageInsights:
            UsageInsightsView()
        case .legalInformation(let tab):
            LegalInformationView(initialTab: tab)
        default:
            ZStack {
                FlickerColors.backgroundPrimary.ignoresSafeArea()
                VStack(spacing: FlickerSpacing.medium) {
                    Text("Destination: \(route.id)")
                        .font(FlickerTypography.titleMedium)
                        .foregroundStyle(FlickerColors.textPrimary)
                    
                    Text("This destination will be fully built in its respective roadmap phase.")
                        .font(FlickerTypography.bodyMedium)
                        .foregroundStyle(FlickerColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, FlickerSpacing.large)
                    
                    FlickerButton(title: "Back to Home", style: .secondary) {
                        router.pop()
                    }
                }
            }
        }
    }
}
