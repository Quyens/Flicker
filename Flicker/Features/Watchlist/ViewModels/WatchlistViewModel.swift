import SwiftUI
import Observation

/// ViewModel managing user's saved watchlist, sorting, genre filtering, and item deletion (ROADMAP Phase 8).
@Observable
@MainActor
public final class WatchlistViewModel {
    public private(set) var state: WatchlistState = .idle
    public var selectedGenreId: Int? = nil {
        didSet {
            applyFilterAndSort()
        }
    }
    public var sortOption: WatchlistSortOption = .recentlyAdded {
        didSet {
            applyFilterAndSort()
        }
    }
    
    private var allItems: [WatchlistItem] = []
    public private(set) var availableGenres: [Genre] = []
    
    private let getWatchlistUseCase: GetWatchlistUseCase
    private let watchlistRepository: WatchlistRepository
    
    public init(
        getWatchlistUseCase: GetWatchlistUseCase? = nil,
        watchlistRepository: WatchlistRepository? = nil
    ) {
        let repo = watchlistRepository ?? AppContainer.shared.watchlistRepository
        self.watchlistRepository = repo
        self.getWatchlistUseCase = getWatchlistUseCase ?? DefaultGetWatchlistUseCase(watchlistRepository: repo)
    }
    
    /// Loads watchlist items from persistent storage.
    public func loadWatchlist() async {
        self.state = .loading
        do {
            let items = try await getWatchlistUseCase.execute(genreId: nil, sortOption: .recentlyAdded)
            self.allItems = items
            
            // Extract distinct genres from saved movies
            var genreMap: [Int: Genre] = [:]
            for item in items {
                for genre in item.movie.genres {
                    genreMap[genre.id] = genre
                }
            }
            self.availableGenres = Array(genreMap.values).sorted { $0.name < $1.name }
            
            applyFilterAndSort()
        } catch {
            AppLogger.general.error("Failed to load watchlist: \(error.localizedDescription)")
            self.state = .error(message: error.localizedDescription)
        }
    }
    
    /// Applies the current genre filter and sort option to allItems.
    private func applyFilterAndSort() {
        if allItems.isEmpty {
            self.state = .empty
            return
        }
        
        var filtered = allItems
        
        // Filter by Genre
        if let genreId = selectedGenreId {
            filtered = filtered.filter { item in
                item.movie.genres.contains { $0.id == genreId }
            }
        }
        
        // Sort items
        switch sortOption {
        case .recentlyAdded:
            filtered.sort { $0.addedAt > $1.addedAt }
        case .ratingHighToLow:
            filtered.sort { $0.movie.rating > $1.movie.rating }
        case .titleAZ:
            filtered.sort { $0.movie.title.localizedCaseInsensitiveCompare($1.movie.title) == .orderedAscending }
        case .releaseYear:
            filtered.sort { ($0.movie.releaseDate ?? $0.movie.releaseYear) > ($1.movie.releaseDate ?? $1.movie.releaseYear) }
        }
        
        if filtered.isEmpty {
            self.state = .empty
        } else {
            self.state = .loaded(filtered)
        }
    }
    
    /// Removes a movie from the watchlist immediately.
    public func removeItem(movieId: String) async {
        do {
            try await watchlistRepository.removeFromWatchlist(movieId: movieId)
            allItems.removeAll { $0.movie.id == movieId }
            applyFilterAndSort()
        } catch {
            AppLogger.general.error("Failed to remove item \(movieId): \(error.localizedDescription)")
        }
    }
}
