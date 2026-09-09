import SwiftUI
import Observation

/// ViewModel managing the Home screen discovery state and user interactions.
@Observable
@MainActor
public final class HomeViewModel {
    public private(set) var state: HomeState = .idle
    public var selectedGenre: Genre?
    public private(set) var watchlistMovieIds: Set<String> = []
    
    private let getHomeFeedUseCase: GetHomeFeedUseCase
    private let watchlistRepository: WatchlistRepository
    
    public init(
        getHomeFeedUseCase: GetHomeFeedUseCase,
        watchlistRepository: WatchlistRepository
    ) {
        self.getHomeFeedUseCase = getHomeFeedUseCase
        self.watchlistRepository = watchlistRepository
    }
    
    /// Loads the consolidated home feed.
    public func loadFeed() async {
        // Prevent reloading if already loaded or loading
        if case .loading = state { return }
        
        state = .loading
        AppLogger.ui.debug("HomeViewModel: Loading home feed...")
        
        do {
            let data = try await getHomeFeedUseCase.execute()
            await loadWatchlistStatus()
            
            if data.isEmpty {
                state = .empty
                AppLogger.ui.info("HomeViewModel: Feed is empty.")
            } else {
                state = .loaded(data)
                AppLogger.ui.info("HomeViewModel: Feed loaded successfully.")
            }
        } catch {
            let errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            state = .error(message: errorMessage)
            AppLogger.ui.error("HomeViewModel: Feed load error: \(errorMessage)")
        }
    }
    
    /// Refreshes the feed (e.g. for pull-to-refresh).
    public func refreshFeed() async {
        AppLogger.ui.debug("HomeViewModel: Refreshing home feed...")
        do {
            let data = try await getHomeFeedUseCase.execute()
            await loadWatchlistStatus()
            if data.isEmpty {
                state = .empty
            } else {
                state = .loaded(data)
            }
        } catch {
            // Keep existing loaded state on silent background refresh if already loaded, otherwise error
            if case .idle = state {
                state = .error(message: error.localizedDescription)
            }
        }
    }
    
    /// Toggles a movie in the user's watchlist.
    public func toggleWatchlist(for movie: Movie) async {
        do {
            if watchlistMovieIds.contains(movie.id) {
                try await watchlistRepository.removeFromWatchlist(movieId: movie.id)
                watchlistMovieIds.remove(movie.id)
                AppLogger.ui.info("Removed movie \(movie.id) from watchlist.")
            } else {
                try await watchlistRepository.addToWatchlist(movie: movie)
                watchlistMovieIds.insert(movie.id)
                AppLogger.ui.info("Added movie \(movie.id) to watchlist.")
            }
        } catch {
            AppLogger.ui.error("Failed to toggle watchlist for \(movie.id): \(error.localizedDescription)")
        }
    }
    
    public func isInWatchlist(_ movieId: String) -> Bool {
        watchlistMovieIds.contains(movieId)
    }
    
    public func selectGenre(_ genre: Genre?) {
        if selectedGenre == genre {
            selectedGenre = nil // Toggle off if already selected
        } else {
            selectedGenre = genre
        }
    }
    
    private func loadWatchlistStatus() async {
        do {
            let watchlist = try await watchlistRepository.getWatchlist()
            watchlistMovieIds = Set(watchlist.map { $0.id })
        } catch {
            AppLogger.ui.error("Failed to load initial watchlist status.")
        }
    }
}
