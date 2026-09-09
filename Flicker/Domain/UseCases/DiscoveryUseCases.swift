import Foundation

/// Data structure holding the discovery feed sections.
public struct DiscoveryFeedData: Sendable {
    public let trending: [Movie]
    public let topRated: [Movie]
    public let newReleases: [Movie]
    public let comingSoon: [Movie]
    
    public init(
        trending: [Movie] = [],
        topRated: [Movie] = [],
        newReleases: [Movie] = [],
        comingSoon: [Movie] = []
    ) {
        self.trending = trending
        self.topRated = topRated
        self.newReleases = newReleases
        self.comingSoon = comingSoon
    }
}

/// Use case to fetch the complete discovery feed sections in parallel.
public final class GetDiscoveryFeedUseCase: Sendable {
    private let movieRepository: MovieRepository
    
    public init(movieRepository: MovieRepository) {
        self.movieRepository = movieRepository
    }
    
    public func execute() async throws -> DiscoveryFeedData {
        async let trending = movieRepository.getTrendingMovies()
        async let topRated = movieRepository.getTopRatedMovies()
        async let newReleases = movieRepository.getNewReleases()
        async let comingSoon = movieRepository.getComingSoonMovies()
        
        return try await DiscoveryFeedData(
            trending: trending,
            topRated: topRated,
            newReleases: newReleases,
            comingSoon: comingSoon
        )
    }
}

/// Use case to discover movies matching multi-criteria filter.
public final class FilterMoviesUseCase: Sendable {
    private let movieRepository: MovieRepository
    
    public init(movieRepository: MovieRepository) {
        self.movieRepository = movieRepository
    }
    
    public func execute(filter: DiscoveryFilter) async throws -> [Movie] {
        try await movieRepository.discoverMovies(filter: filter)
    }
}
