import Foundation

/// Data structure containing all content required to render the Flicker Home discovery feed.
public struct HomeFeedData: Hashable, Sendable {
    public let featuredMovie: Movie?
    public let continueWatching: [WatchHistoryItem]
    public let trendingMovies: [Movie]
    public let popularMovies: [Movie]
    public let genres: [Genre]
    
    public init(
        featuredMovie: Movie?,
        continueWatching: [WatchHistoryItem],
        trendingMovies: [Movie],
        popularMovies: [Movie],
        genres: [Genre]
    ) {
        self.featuredMovie = featuredMovie
        self.continueWatching = continueWatching
        self.trendingMovies = trendingMovies
        self.popularMovies = popularMovies
        self.genres = genres
    }
    
    public var isEmpty: Bool {
        featuredMovie == nil &&
        continueWatching.isEmpty &&
        trendingMovies.isEmpty &&
        popularMovies.isEmpty
    }
    
    /// Top featured movies for the swipeable hero banner carousel
    public var featuredMovies: [Movie] {
        var list: [Movie] = []
        if let featured = featuredMovie {
            list.append(featured)
        }
        for movie in trendingMovies where movie.id != featuredMovie?.id {
            list.append(movie)
            if list.count >= 5 { break }
        }
        return list
    }
}

/// Use case protocol for fetching the consolidated Home feed.
public protocol GetHomeFeedUseCase: Sendable {
    func execute() async throws -> HomeFeedData
}

/// Default implementation aggregating data from MovieRepository and HistoryRepository.
public final class DefaultGetHomeFeedUseCase: GetHomeFeedUseCase, @unchecked Sendable {
    private let movieRepository: MovieRepository
    private let historyRepository: HistoryRepository
    
    public init(
        movieRepository: MovieRepository,
        historyRepository: HistoryRepository
    ) {
        self.movieRepository = movieRepository
        self.historyRepository = historyRepository
    }
    
    public func execute() async throws -> HomeFeedData {
        async let featuredTask = movieRepository.getFeaturedMovie()
        async let trendingTask = movieRepository.getTrendingMovies()
        async let popularTask = movieRepository.getPopularMovies()
        async let historyTask = historyRepository.getHistory()
        
        let (featured, trending, popular, history) = try await (
            featuredTask,
            trendingTask,
            popularTask,
            historyTask
        )
        
        // Extract distinct genres from trending and popular movies
        var distinctGenres: [Genre] = []
        var seenGenreIds = Set<Int>()
        for movie in (trending + popular) {
            for genre in movie.genres {
                if !seenGenreIds.contains(genre.id) {
                    seenGenreIds.insert(genre.id)
                    distinctGenres.append(genre)
                }
            }
        }
        
        return HomeFeedData(
            featuredMovie: featured,
            continueWatching: history,
            trendingMovies: trending,
            popularMovies: popular,
            genres: distinctGenres
        )
    }
}
