import Foundation

/// Data structure containing full movie detail and recommended similar titles.
public struct MovieDetailData: Hashable, Sendable {
    public let movie: Movie
    public let similarMovies: [Movie]
    
    public init(movie: Movie, similarMovies: [Movie]) {
        self.movie = movie
        self.similarMovies = similarMovies
    }
}

/// Use case protocol for fetching complete movie metadata and recommendations.
public protocol GetMovieDetailUseCase: Sendable {
    func execute(movieId: String) async throws -> MovieDetailData
}

/// Default implementation aggregating data from MovieRepository.
public final class DefaultGetMovieDetailUseCase: GetMovieDetailUseCase, @unchecked Sendable {
    private let movieRepository: MovieRepository
    
    public init(movieRepository: MovieRepository) {
        self.movieRepository = movieRepository
    }
    
    public func execute(movieId: String) async throws -> MovieDetailData {
        async let detailTask = movieRepository.getMovieDetail(id: movieId)
        async let similarTask = movieRepository.getSimilarMovies(movieId: movieId)
        
        let (movie, similar) = try await (detailTask, similarTask)
        
        return MovieDetailData(movie: movie, similarMovies: similar)
    }
}
