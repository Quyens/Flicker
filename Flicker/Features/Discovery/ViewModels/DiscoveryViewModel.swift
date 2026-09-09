import Foundation
import SwiftUI

/// View model orchestrating movie discovery, tab categories, and advanced filtering.
@Observable
@MainActor
public final class DiscoveryViewModel {
    // MARK: - State
    public private(set) var state: DiscoveryState = .idle
    public var filter: DiscoveryFilter
    public var isFilterSheetPresented: Bool = false
    public var availableGenres: [Genre] = [
        MockData.sciFi,
        MockData.action,
        MockData.drama,
        MockData.adventure,
        MockData.thriller,
        MockData.crime,
        MockData.animation
    ]
    
    // MARK: - Dependencies
    private let movieRepository: MovieRepository
    private let getDiscoveryFeedUseCase: GetDiscoveryFeedUseCase
    private let filterMoviesUseCase: FilterMoviesUseCase
    
    // MARK: - Init
    public init(
        movieRepository: MovieRepository? = nil,
        initialCategory: DiscoveryCategory? = nil
    ) {
        let repo = movieRepository ?? AppContainer.shared.movieRepository
        self.movieRepository = repo
        self.getDiscoveryFeedUseCase = GetDiscoveryFeedUseCase(movieRepository: repo)
        self.filterMoviesUseCase = FilterMoviesUseCase(movieRepository: repo)
        self.filter = DiscoveryFilter(category: initialCategory ?? .all)
    }
    
    // MARK: - Actions
    
    /// Loads movies based on current active filter.
    public func loadDiscovery() async {
        state = .loading
        do {
            let movies = try await filterMoviesUseCase.execute(filter: filter)
            if movies.isEmpty {
                state = .empty(filter)
            } else {
                state = .loaded(movies: movies)
            }
        } catch {
            AppLogger.ui.error("Failed to load discovery: \(error.localizedDescription)")
            state = .error(error.localizedDescription)
        }
    }
    
    /// Switches category tab (Top Rated, New Releases, Coming Soon, Trending, All).
    public func selectCategory(_ category: DiscoveryCategory) {
        guard filter.category != category else { return }
        filter.category = category
        Task {
            await loadDiscovery()
        }
    }
    
    /// Quick toggles a genre filter from the horizontal pill list.
    public func toggleGenre(_ genre: Genre) {
        if filter.genre?.id == genre.id {
            filter.genre = nil
        } else {
            filter.genre = genre
        }
        Task {
            await loadDiscovery()
        }
    }
    
    /// Applies a newly configured filter from the advanced filter sheet.
    public func applyFilter(_ newFilter: DiscoveryFilter) {
        self.filter = newFilter
        self.isFilterSheetPresented = false
        Task {
            await loadDiscovery()
        }
    }
    
    /// Resets all filters back to defaults for the current category.
    public func resetFilters() {
        filter.reset()
        Task {
            await loadDiscovery()
        }
    }
}
