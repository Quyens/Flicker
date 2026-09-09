import Foundation

/// Dependency Injection Container managing core services and repositories.
/// Supports testability and swapping between production and mock implementations (AGENTS.md Section 8).
@MainActor
public final class AppContainer {
    public static let shared = AppContainer()
    
    public let configuration: AppConfiguration
    public let router: NavigationRouter
    public let apiClient: APIClient
    public let movieRepository: MovieRepository
    public let watchlistRepository: WatchlistRepository
    public let historyRepository: HistoryRepository
    public let searchHistoryRepository: SearchHistoryRepository
    public let userRepository: UserRepository
    public let reviewRepository: ReviewRepository
    public let notificationRepository: NotificationRepository
    public let downloadRepository: DownloadRepository
    public let recommendationRepository: RecommendationRepository
    public let subscriptionRepository: SubscriptionRepository
    public let analyticsRepository: AnalyticsRepository
    
    public init(
        configuration: AppConfiguration = .shared,
        router: NavigationRouter? = nil,
        apiClient: APIClient? = nil,
        movieRepository: MovieRepository? = nil,
        watchlistRepository: WatchlistRepository = UserDefaultsWatchlistRepository(),
        historyRepository: HistoryRepository = UserDefaultsHistoryRepository(),
        searchHistoryRepository: SearchHistoryRepository = UserDefaultsSearchHistoryRepository(),
        userRepository: UserRepository = LocalUserRepository(),
        reviewRepository: ReviewRepository = UserDefaultsReviewRepository(),
        notificationRepository: NotificationRepository = LocalNotificationRepository(),
        downloadRepository: DownloadRepository = LocalDownloadRepository(),
        recommendationRepository: RecommendationRepository? = nil,
        subscriptionRepository: SubscriptionRepository = LocalSubscriptionRepository(),
        analyticsRepository: AnalyticsRepository = LocalAnalyticsRepository()
    ) {
        self.configuration = configuration
        self.router = router ?? NavigationRouter()
        
        // Configure default headers with optional authorization token
        var defaultHeaders: [String: String] = [
            "Accept": "application/json"
        ]
        if let token = configuration.apiAccessToken {
            defaultHeaders["Authorization"] = "Bearer \(token)"
        }
        
        let resolvedAPIClient = apiClient ?? DefaultAPIClient(
            baseURL: configuration.apiBaseURL,
            defaultHeaders: defaultHeaders
        )
        self.apiClient = resolvedAPIClient
        
        // MovieRepository defaults to RemoteMovieRepository backed by Mock fallback
        let resolvedMovieRepository = movieRepository ?? RemoteMovieRepository(
            apiClient: resolvedAPIClient,
            fallbackRepository: MockMovieRepository()
        )
        self.movieRepository = resolvedMovieRepository
        
        self.watchlistRepository = watchlistRepository
        self.historyRepository = historyRepository
        self.searchHistoryRepository = searchHistoryRepository
        self.userRepository = userRepository
        self.reviewRepository = reviewRepository
        self.notificationRepository = notificationRepository
        self.downloadRepository = downloadRepository
        self.recommendationRepository = recommendationRepository ?? LocalRecommendationRepository(
            movieRepository: resolvedMovieRepository,
            historyRepository: historyRepository,
            watchlistRepository: watchlistRepository
        )
        self.subscriptionRepository = subscriptionRepository
        self.analyticsRepository = analyticsRepository
    }
}
