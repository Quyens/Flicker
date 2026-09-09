import SwiftUI
import Observation

/// ViewModel managing the Movie Detail screen data, playback actions, and watchlist persistence.
@Observable
@MainActor
public final class MovieDetailViewModel {
    public private(set) var state: MovieDetailState = .idle
    public private(set) var isInWatchlist: Bool = false
    
    public let movieId: String
    private let getMovieDetailUseCase: GetMovieDetailUseCase
    private let watchlistRepository: WatchlistRepository
    
    public init(
        movieId: String,
        getMovieDetailUseCase: GetMovieDetailUseCase,
        watchlistRepository: WatchlistRepository
    ) {
        self.movieId = movieId
        self.getMovieDetailUseCase = getMovieDetailUseCase
        self.watchlistRepository = watchlistRepository
    }
    
    /// Loads complete movie detail and check watchlist status.
    public func loadDetail() async {
        if case .loading = state { return }
        
        state = .loading
        AppLogger.ui.debug("MovieDetailViewModel: Loading movie detail for ID: \(self.movieId)...")
        
        do {
            let data = try await getMovieDetailUseCase.execute(movieId: movieId)
            self.isInWatchlist = try await watchlistRepository.isInWatchlist(movieId: movieId)
            self.state = .loaded(data)
            AppLogger.ui.info("MovieDetailViewModel: Successfully loaded movie \(data.movie.title)")
            
            // Track Movie Opened event (Phase 17)
            AnalyticsService.shared.track(
                type: .movieOpened,
                title: "Viewed Movie Details",
                subtitle: data.movie.title,
                parameters: ["movie_id": data.movie.id, "title": data.movie.title]
            )
        } catch {
            let errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            self.state = .error(message: errorMessage)
            AppLogger.ui.error("MovieDetailViewModel: Error loading movie \(self.movieId): \(errorMessage)")
        }
    }
    
    /// Toggles adding or removing the current movie from the user's watchlist.
    public func toggleWatchlist() async {
        guard case .loaded(let data) = state else { return }
        
        do {
            if isInWatchlist {
                try await watchlistRepository.removeFromWatchlist(movieId: self.movieId)
                isInWatchlist = false
                AppLogger.ui.info("Movie \(self.movieId) removed from watchlist.")
                
                AnalyticsService.shared.track(
                    type: .watchlistAction,
                    title: "Removed from Watchlist",
                    subtitle: data.movie.title,
                    parameters: ["movie_id": data.movie.id, "action": "removed"]
                )
            } else {
                try await watchlistRepository.addToWatchlist(movie: data.movie)
                isInWatchlist = true
                AppLogger.ui.info("Movie \(self.movieId) added to watchlist.")
                
                AnalyticsService.shared.track(
                    type: .watchlistAction,
                    title: "Added to Watchlist",
                    subtitle: data.movie.title,
                    parameters: ["movie_id": data.movie.id, "action": "added"]
                )
            }
        } catch {
            AppLogger.ui.error("Failed to toggle watchlist for movie \(self.movieId): \(error.localizedDescription)")
        }
    }
}
