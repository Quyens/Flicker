import Foundation

/// Dependency Injection Container managing core services and future repositories.
/// Supports testability and swapping between production and mock implementations (AGENTS.md Section 8).
@MainActor
public final class AppContainer {
    public static let shared = AppContainer()
    
    public let configuration: AppConfiguration
    public let router: NavigationRouter
    public let movieRepository: MovieRepository
    public let watchlistRepository: WatchlistRepository
    public let historyRepository: HistoryRepository
    
    public init(
        configuration: AppConfiguration = .shared,
        router: NavigationRouter? = nil,
        movieRepository: MovieRepository = MockMovieRepository(),
        watchlistRepository: WatchlistRepository = MockWatchlistRepository(),
        historyRepository: HistoryRepository = MockHistoryRepository()
    ) {
        self.configuration = configuration
        self.router = router ?? NavigationRouter()
        self.movieRepository = movieRepository
        self.watchlistRepository = watchlistRepository
        self.historyRepository = historyRepository
    }
}
