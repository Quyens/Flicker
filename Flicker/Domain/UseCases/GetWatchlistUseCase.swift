import Foundation

/// Use case retrieving saved watchlist items with optional filtering and sorting (AGENTS.md Section 4 & 5).
public protocol GetWatchlistUseCase: Sendable {
    func execute(genreId: Int?, sortOption: WatchlistSortOption) async throws -> [WatchlistItem]
}

public final class DefaultGetWatchlistUseCase: GetWatchlistUseCase, Sendable {
    private let watchlistRepository: WatchlistRepository
    
    public init(watchlistRepository: WatchlistRepository) {
        self.watchlistRepository = watchlistRepository
    }
    
    public func execute(genreId: Int?, sortOption: WatchlistSortOption) async throws -> [WatchlistItem] {
        var items = try await watchlistRepository.getWatchlistItems()
        
        // 1. Filter by Genre if specified
        if let genreId {
            items = items.filter { item in
                item.movie.genres.contains { $0.id == genreId }
            }
        }
        
        // 2. Sort items according to option
        switch sortOption {
        case .recentlyAdded:
            items.sort { $0.addedAt > $1.addedAt }
        case .ratingHighToLow:
            items.sort { $0.movie.rating > $1.movie.rating }
        case .titleAZ:
            items.sort { $0.movie.title.localizedCaseInsensitiveCompare($1.movie.title) == .orderedAscending }
        case .releaseYear:
            items.sort { ($0.movie.releaseDate ?? $0.movie.releaseYear) > ($1.movie.releaseDate ?? $1.movie.releaseYear) }
        }
        
        return items
    }
}
