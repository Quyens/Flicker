import SwiftUI
import Observation

/// ViewModel coordinating movie search debouncing, filtering, and history (ROADMAP Phase 7).
@Observable
@MainActor
public final class SearchViewModel {
    public var query: String = "" {
        didSet {
            if query != oldValue {
                onQueryChanged()
            }
        }
    }
    
    public var filter: SearchFilter = SearchFilter()
    public var isFilterSheetPresented: Bool = false
    public private(set) var state: SearchState = .idle
    public private(set) var recentSearches: [String] = []
    
    private let searchUseCase: SearchMoviesUseCase
    private let searchHistoryRepository: SearchHistoryRepository
    private var searchDebounceTask: Task<Void, Never>?
    
    public init(
        searchUseCase: SearchMoviesUseCase? = nil,
        searchHistoryRepository: SearchHistoryRepository? = nil
    ) {
        let historyRepo = searchHistoryRepository ?? AppContainer.shared.searchHistoryRepository
        self.searchHistoryRepository = historyRepo
        self.searchUseCase = searchUseCase ?? DefaultSearchMoviesUseCase(
            movieRepository: AppContainer.shared.movieRepository,
            searchHistoryRepository: historyRepo
        )
    }
    
    /// Loads saved recent search keywords from persistence.
    public func loadRecentSearches() async {
        let history = await searchHistoryRepository.getRecentSearches()
        self.recentSearches = history
    }
    
    /// Triggered whenever the user modifies the search text field.
    public func onQueryChanged() {
        searchDebounceTask?.cancel()
        
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty && !filter.isActive {
            state = .idle
            return
        }
        
        searchDebounceTask = Task { [weak self] in
            // 350ms cinematic debounce
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled else { return }
            
            await self?.performSearch()
        }
    }
    
    /// Performs movie search through SearchMoviesUseCase.
    public func performSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed.isEmpty && !filter.isActive {
            self.state = .idle
            return
        }
        
        self.state = .searching
        
        do {
            let results = try await searchUseCase.execute(query: trimmed, filter: filter)
            
            if results.isEmpty {
                self.state = .empty(query: trimmed.isEmpty ? "Applied Filters" : trimmed)
            } else {
                self.state = .loaded(results)
            }
            
            // Refresh history after a successful search
            await self.loadRecentSearches()
            
            // Track Search event (Phase 17)
            if !trimmed.isEmpty {
                AnalyticsService.shared.track(
                    type: .search,
                    title: "Searched Movies",
                    subtitle: "\"\(trimmed)\" (\(results.count) results)",
                    parameters: ["query": trimmed, "count": "\(results.count)"]
                )
            }
        } catch {
            if Task.isCancelled { return }
            AppLogger.general.error("Search failed: \(error.localizedDescription)")
            self.state = .error(message: error.localizedDescription)
        }
    }
    
    /// Selects a query from recent searches and immediately executes search.
    public func selectRecentSearch(_ term: String) {
        self.query = term
        // onQueryChanged will be invoked by didSet
    }
    
    /// Removes an individual keyword from search history.
    public func removeRecentSearch(_ term: String) async {
        await searchHistoryRepository.removeSearch(query: term)
        await loadRecentSearches()
    }
    
    /// Clears all stored search queries.
    public func clearAllRecentSearches() async {
        await searchHistoryRepository.clearAll()
        self.recentSearches = []
    }
    
    /// Applies updated filter parameters and refreshes search.
    public func applyFilter(_ newFilter: SearchFilter) {
        self.filter = newFilter
        Task {
            await performSearch()
        }
    }
    
    /// Resets filters and refreshes current query search.
    public func resetFilter() {
        self.filter.reset()
        Task {
            await performSearch()
        }
    }
    
    /// Retries the last search action.
    public func retry() async {
        await performSearch()
    }
}
