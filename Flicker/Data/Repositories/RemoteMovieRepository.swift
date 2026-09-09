import Foundation

/// Remote implementation of MovieRepository connecting to movie backend via APIClient (ROADMAP Phase 4).
public final class RemoteMovieRepository: MovieRepository, @unchecked Sendable {
    private let apiClient: APIClient
    private let fallbackRepository: MovieRepository?
    
    public init(
        apiClient: APIClient,
        fallbackRepository: MovieRepository? = MockMovieRepository()
    ) {
        self.apiClient = apiClient
        self.fallbackRepository = fallbackRepository
    }
    
    public func getTrendingMovies() async throws -> [Movie] {
        do {
            let responseDTO: MovieResponseDTO = try await apiClient.request(MovieEndpoint.trending())
            let movies = responseDTO.results.map { MovieMapper.toDomain(dto: $0) }
            guard !movies.isEmpty else {
                return try await fallbackRepository?.getTrendingMovies() ?? []
            }
            return movies
        } catch {
            AppLogger.network.warning("Remote trending request failed (\(error.localizedDescription)). Engaging fallback.")
            if let fallback = fallbackRepository {
                return try await fallback.getTrendingMovies()
            }
            throw error
        }
    }
    
    public func getPopularMovies() async throws -> [Movie] {
        do {
            let responseDTO: MovieResponseDTO = try await apiClient.request(MovieEndpoint.popular())
            let movies = responseDTO.results.map { MovieMapper.toDomain(dto: $0) }
            guard !movies.isEmpty else {
                return try await fallbackRepository?.getPopularMovies() ?? []
            }
            return movies
        } catch {
            AppLogger.network.warning("Remote popular request failed (\(error.localizedDescription)). Engaging fallback.")
            if let fallback = fallbackRepository {
                return try await fallback.getPopularMovies()
            }
            throw error
        }
    }
    
    public func getFeaturedMovie() async throws -> Movie? {
        do {
            let trending = try await getTrendingMovies()
            guard let first = trending.first else {
                return try await fallbackRepository?.getFeaturedMovie()
            }
            // Mark top trending title as featured
            return Movie(
                id: first.id,
                title: first.title,
                overview: first.overview,
                posterURL: first.posterURL,
                backdropURL: first.backdropURL,
                rating: first.rating,
                voteCount: first.voteCount,
                releaseYear: first.releaseYear,
                releaseDate: first.releaseDate,
                runtimeMinutes: first.runtimeMinutes,
                genres: first.genres,
                cast: first.cast,
                directors: first.directors,
                trailerURL: first.trailerURL,
                videoURL: first.videoURL,
                seasons: first.seasons,
                isFeatured: true
            )
        } catch {
            return try await fallbackRepository?.getFeaturedMovie()
        }
    }
    
    public func getMovieDetail(id: String) async throws -> Movie {
        do {
            let dto: MovieDTO = try await apiClient.request(MovieEndpoint.detail(id: id))
            return MovieMapper.toDomain(dto: dto)
        } catch {
            AppLogger.network.warning("Remote movie detail request failed for id \(id) (\(error.localizedDescription)). Engaging fallback.")
            if let fallback = fallbackRepository {
                return try await fallback.getMovieDetail(id: id)
            }
            throw error
        }
    }
    
    public func searchMovies(query: String) async throws -> [Movie] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        
        do {
            let responseDTO: MovieResponseDTO = try await apiClient.request(MovieEndpoint.search(query: trimmed))
            let movies = responseDTO.results.map { MovieMapper.toDomain(dto: $0) }
            guard !movies.isEmpty else {
                return try await fallbackRepository?.searchMovies(query: query) ?? []
            }
            return movies
        } catch {
            AppLogger.network.warning("Remote search request failed (\(error.localizedDescription)). Engaging fallback.")
            if let fallback = fallbackRepository {
                return try await fallback.searchMovies(query: query)
            }
            throw error
        }
    }
    
    public func getSimilarMovies(movieId: String) async throws -> [Movie] {
        if let fallback = fallbackRepository {
            return try await fallback.getSimilarMovies(movieId: movieId)
        }
        return []
    }
    
    public func getTopRatedMovies() async throws -> [Movie] {
        if let fallback = fallbackRepository {
            return try await fallback.getTopRatedMovies()
        }
        return []
    }
    
    public func getNewReleases() async throws -> [Movie] {
        if let fallback = fallbackRepository {
            return try await fallback.getNewReleases()
        }
        return []
    }
    
    public func getComingSoonMovies() async throws -> [Movie] {
        if let fallback = fallbackRepository {
            return try await fallback.getComingSoonMovies()
        }
        return []
    }
    
    public func discoverMovies(filter: DiscoveryFilter) async throws -> [Movie] {
        if let fallback = fallbackRepository {
            return try await fallback.discoverMovies(filter: filter)
        }
        return []
    }
}

