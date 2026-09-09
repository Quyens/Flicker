import Foundation

/// Implementation of RecommendationRepository calculating on-device affinities and smart intent matching
public actor LocalRecommendationRepository: RecommendationRepository {
    private let movieRepository: MovieRepository
    private let historyRepository: HistoryRepository
    private let watchlistRepository: WatchlistRepository
    private let matcher: SmartQueryMatcher
    
    public init(
        movieRepository: MovieRepository,
        historyRepository: HistoryRepository,
        watchlistRepository: WatchlistRepository,
        matcher: SmartQueryMatcher = SmartQueryMatcher()
    ) {
        self.movieRepository = movieRepository
        self.historyRepository = historyRepository
        self.watchlistRepository = watchlistRepository
        self.matcher = matcher
    }
    
    public func getPersonalizedClusters() async throws -> [RecommendationCluster] {
        // 1. Gather candidate pool of movies
        async let trending = (try? await movieRepository.getTrendingMovies()) ?? []
        async let popular = (try? await movieRepository.getPopularMovies()) ?? []
        async let topRated = (try? await movieRepository.getTopRatedMovies()) ?? []
        
        let allCandidates = Array(Set(await (trending + popular + topRated)))
        
        // 2. Fetch user activity signals
        let history = (try? await historyRepository.getHistory()) ?? []
        let watchlist = (try? await watchlistRepository.getWatchlist()) ?? []
        
        let watchedMovieIds = Set(history.map { $0.movie.id })
        let watchlistMovieIds = Set(watchlist.map { $0.id })
        let interactedMovieIds = watchedMovieIds.union(watchlistMovieIds)
        
        // 3. Compute Genre and Cast Affinities
        var genreScores: [Int: (genre: Genre, score: Double)] = [:]
        var actorScores: [String: Double] = [:]
        
        for item in history {
            let weight = (item.progressPercentage >= 0.85) ? 3.0 : 1.5
            for genre in item.movie.genres {
                genreScores[genre.id, default: (genre, 0)].score += weight
            }
            for actor in item.movie.cast {
                actorScores[actor.name, default: 0] += weight
            }
        }
        
        for movie in watchlist {
            for genre in movie.genres {
                genreScores[genre.id, default: (genre, 0)].score += 2.0
            }
            for actor in movie.cast {
                actorScores[actor.name, default: 0] += 1.5
            }
        }
        
        var clusters: [RecommendationCluster] = []
        
        // Cluster 1: Top Picks For You (Weighted scoring)
        var scoredCandidates: [(movie: Movie, score: Double)] = []
        for movie in allCandidates where !watchedMovieIds.contains(movie.id) {
            var score = movie.rating * 1.5
            for genre in movie.genres {
                if let genreAffinity = genreScores[genre.id] {
                    score += genreAffinity.score * 2.5
                }
            }
            for actor in movie.cast {
                if let actorAffinity = actorScores[actor.name] {
                    score += actorAffinity * 2.0
                }
            }
            scoredCandidates.append((movie, score))
        }
        
        scoredCandidates.sort { $0.score > $1.score }
        let topPicks = scoredCandidates.prefix(10).map { $0.movie }
        if !topPicks.isEmpty {
            clusters.append(
                RecommendationCluster(
                    id: "top-picks-for-you",
                    title: "Dành Riêng Cho Bạn",
                    subtitle: "Tuyển chọn phù hợp với gu điện ảnh của bạn",
                    badge: "98% MATCH",
                    type: .forYou,
                    movies: topPicks
                )
            )
        }
        
        // Cluster 2: Because You Watched [Last Movie]
        if let lastWatched = history.first?.movie {
            let similar = (try? await movieRepository.getSimilarMovies(movieId: lastWatched.id)) ?? []
            let filteredSimilar = similar.filter { !watchedMovieIds.contains($0.id) }
            if !filteredSimilar.isEmpty {
                clusters.append(
                    RecommendationCluster(
                        id: "because-watched-\(lastWatched.id)",
                        title: "Vì bạn đã xem \(lastWatched.title)",
                        subtitle: "Những tác phẩm có phong cách và chủ đề tương đồng",
                        badge: "GỢI Ý THEO PHIM",
                        type: .becauseYouWatched(movieTitle: lastWatched.title),
                        movies: filteredSimilar
                    )
                )
            }
        }
        
        // Cluster 3: Favorite Genre
        if let topGenreTuple = genreScores.values.max(by: { $0.score < $1.score }) {
            let topGenre = topGenreTuple.genre
            let genreMovies = allCandidates.filter { movie in
                movie.genres.contains { $0.id == topGenre.id } && !watchedMovieIds.contains(movie.id)
            }
            if !genreMovies.isEmpty {
                clusters.append(
                    RecommendationCluster(
                        id: "top-genre-\(topGenre.id)",
                        title: "Yêu thích \(topGenre.name)",
                        subtitle: "Dựa trên thể loại bạn tương tác nhiều nhất",
                        badge: "GU CỦA BẠN",
                        type: .topGenre(genreName: topGenre.name),
                        movies: Array(genreMovies.prefix(10))
                    )
                )
            }
        }
        
        // Cluster 4: Favorite Actor
        if let topActor = actorScores.max(by: { $0.value < $1.value })?.key {
            let actorMovies = allCandidates.filter { movie in
                movie.cast.contains { $0.name.caseInsensitiveCompare(topActor) == .orderedSame }
            }
            if !actorMovies.isEmpty {
                clusters.append(
                    RecommendationCluster(
                        id: "favorite-actor-\(topActor)",
                        title: "Ngôi sao: \(topActor)",
                        subtitle: "Những bộ phim đặc sắc với sự góp mặt của diễn viên này",
                        badge: "DIỄN VIÊN",
                        type: .actorAffinity(actorName: topActor),
                        movies: Array(actorMovies.prefix(8))
                    )
                )
            }
        }
        
        // Fallback / High Acclaimed Cluster if needed
        let criticallyAcclaimed = allCandidates.filter { $0.rating >= 8.5 && !interactedMovieIds.contains($0.id) }
        if !criticallyAcclaimed.isEmpty {
            clusters.append(
                RecommendationCluster(
                    id: "critically-acclaimed",
                    title: "Kiệt Tác Được Tán Dương",
                    subtitle: "Những tác phẩm đạt điểm đánh giá từ 8.5 trở lên",
                    badge: "ĐỈNH CAO",
                    type: .forYou,
                    movies: Array(criticallyAcclaimed.prefix(8))
                )
            )
        }
        
        return clusters
    }
    
    public func getSimilarMovies(movieId: String) async throws -> [Movie] {
        try await movieRepository.getSimilarMovies(movieId: movieId)
    }
    
    public func getSmartRecommendations(query: String) async throws -> [Movie] {
        let intent = matcher.parseIntent(from: query)
        
        async let trending = (try? await movieRepository.getTrendingMovies()) ?? []
        async let popular = (try? await movieRepository.getPopularMovies()) ?? []
        async let topRated = (try? await movieRepository.getTopRatedMovies()) ?? []
        
        let pool = Array(Set(await (trending + popular + topRated)))
        return matcher.matchAndRank(movies: pool, intent: intent)
    }
    
    public func getUserAffinities() async throws -> UserAffinities {
        let history = (try? await historyRepository.getHistory()) ?? []
        let watchlist = (try? await watchlistRepository.getWatchlist()) ?? []
        
        var genreCounts: [Genre: Int] = [:]
        var actorCounts: [String: Int] = [:]
        var directorCounts: [String: Int] = [:]
        var ratings: [Double] = []
        
        for item in history {
            ratings.append(item.movie.rating)
            for genre in item.movie.genres {
                genreCounts[genre, default: 0] += 1
            }
            for actor in item.movie.cast {
                actorCounts[actor.name, default: 0] += 1
            }
            for director in item.movie.directors {
                directorCounts[director.name, default: 0] += 1
            }
        }
        
        for movie in watchlist {
            ratings.append(movie.rating)
            for genre in movie.genres {
                genreCounts[genre, default: 0] += 1
            }
            for actor in movie.cast {
                actorCounts[actor.name, default: 0] += 1
            }
            for director in movie.directors {
                directorCounts[director.name, default: 0] += 1
            }
        }
        
        let sortedGenres = genreCounts.sorted { $0.value > $1.value }.map { $0.key }
        let sortedActors = actorCounts.sorted { $0.value > $1.value }.map { $0.key }
        let sortedDirectors = directorCounts.sorted { $0.value > $1.value }.map { $0.key }
        
        let avgRating = ratings.isEmpty ? 0.0 : (ratings.reduce(0.0, +) / Double(ratings.count))
        let totalItems = history.count + watchlist.count
        
        return UserAffinities(
            favoriteGenres: Array(sortedGenres.prefix(5)),
            favoriteActors: Array(sortedActors.prefix(5)),
            favoriteDirectors: Array(sortedDirectors.prefix(3)),
            averageWatchedRating: avgRating,
            totalItemsAnalyzed: totalItems
        )
    }
}
