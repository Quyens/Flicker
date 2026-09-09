import Foundation

/// Thread-safe in-memory mock implementation of WatchlistRepository.
public actor MockWatchlistRepository: WatchlistRepository {
    private var items: [String: Movie] = [:]
    
    public init(initialMovies: [Movie] = []) {
        for movie in initialMovies {
            items[movie.id] = movie
        }
    }
    
    public func getWatchlist() async throws -> [Movie] {
        Array(items.values)
    }
    
    public func addToWatchlist(movie: Movie) async throws {
        items[movie.id] = movie
    }
    
    public func removeFromWatchlist(movieId: String) async throws {
        items.removeValue(forKey: movieId)
    }
    
    public func isInWatchlist(movieId: String) async throws -> Bool {
        items[movieId] != nil
    }
}
