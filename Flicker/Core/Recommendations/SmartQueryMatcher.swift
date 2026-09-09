import Foundation

/// Core NLP / Rule-based engine that decodes user prompts or natural mood queries into movie matches
public struct SmartQueryMatcher: Sendable {
    
    public init() {}
    
    /// Parses natural text and extracts search intent constraints
    public func parseIntent(from query: String) -> SmartQueryIntent {
        let lower = query.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        
        var targetGenres: [Genre] = []
        var maxDurationMinutes: Int? = nil
        var minRating: Double? = nil
        var targetActorOrDirector: String? = nil
        var moodKeywords: [String] = []
        
        // 1. Duration intent
        if lower.contains("short") || lower.contains("ngắn") || lower.contains("quick") || lower.contains("< 110") || lower.contains("<105") {
            maxDurationMinutes = 110
            moodKeywords.append("short")
        } else if lower.contains("epic") || lower.contains("dài") || lower.contains("deep") {
            moodKeywords.append("epic")
        }
        
        // 2. Rating intent
        if lower.contains("best") || lower.contains("hay nhất") || lower.contains("top rated") || lower.contains("masterpiece") || lower.contains("kiệt tác") || lower.contains("oscar") {
            minRating = 8.0
            moodKeywords.append("acclaimed")
        }
        
        // 3. Genre & Mood intent mapping
        let genreMappings: [(keywords: [String], genre: Genre)] = [
            (["thriller", "giật gân", "kịch tính", "hồi hộp", "suspense", "tension"], Genre(id: 53, name: "Thriller")),
            (["funny", "comedy", "hài", "hài hước", "vui", "laugh", "cheerful", "feel-good"], Genre(id: 35, name: "Comedy")),
            (["sci-fi", "scifi", "khoa học viễn tưởng", "space", "vũ trụ", "future", "mind-bending"], Genre(id: 878, name: "Sci-Fi")),
            (["action", "hành động", "fight", "cháy nổ", "combat"], Genre(id: 28, name: "Action")),
            (["horror", "kinh dị", "scary", "sợ hãi", "creepy", "ghost", "ma"], Genre(id: 27, name: "Horror")),
            (["drama", "tâm lý", "chính kịch", "cảm động", "emotional", "deep"], Genre(id: 18, name: "Drama")),
            (["romance", "lãng mạn", "tình cảm", "love", "yêu"], Genre(id: 10749, name: "Romance")),
            (["mystery", "bí ẩn", "trinh thám", "investigation", "detective"], Genre(id: 9648, name: "Mystery")),
            (["adventure", "phiêu lưu", "journey", "thám hiểm"], Genre(id: 12, name: "Adventure")),
            (["animation", "hoạt hình", "anime", "cartoon"], Genre(id: 16, name: "Animation"))
        ]
        
        for mapping in genreMappings {
            if mapping.keywords.contains(where: { lower.contains($0) }) {
                targetGenres.append(mapping.genre)
            }
        }
        
        // 4. Specific actors / directors recognition
        let notableNames = [
            "christopher nolan", "nolan",
            "cillian murphy", "murphy",
            "leonardo dicaprio", "dicaprio",
            "denis villeneuve", "villeneuve",
            "timothée chalamet", "chalamet",
            "zendaya", "florence pugh",
            "robert downey", "downey",
            "matt damon", "damon",
            "matthew mcconaughey", "mcconaughey",
            "anne hathaway", "hathaway",
            "tom hardy", "hardy",
            "christian bale", "bale",
            "joaquin phoenix", "phoenix"
        ]
        
        for name in notableNames {
            if lower.contains(name) {
                targetActorOrDirector = name
                break
            }
        }
        
        // 5. Reference movie recognition (e.g., "Like Interstellar", "Giống Dune")
        if lower.contains("interstellar") {
            moodKeywords.append("interstellar")
            if !targetGenres.contains(where: { $0.id == 878 }) {
                targetGenres.append(Genre(id: 878, name: "Sci-Fi"))
            }
        } else if lower.contains("dune") {
            moodKeywords.append("dune")
            if !targetGenres.contains(where: { $0.id == 878 }) {
                targetGenres.append(Genre(id: 878, name: "Sci-Fi"))
            }
        } else if lower.contains("oppenheimer") {
            moodKeywords.append("oppenheimer")
            if !targetGenres.contains(where: { $0.id == 18 }) {
                targetGenres.append(Genre(id: 18, name: "Drama"))
            }
        }
        
        return SmartQueryIntent(
            rawQuery: query,
            targetGenres: targetGenres,
            maxDurationMinutes: maxDurationMinutes,
            minRating: minRating,
            targetActorOrDirector: targetActorOrDirector,
            moodKeywords: moodKeywords
        )
    }
    
    /// Scores and ranks candidate movies against the parsed intent
    public func matchAndRank(movies: [Movie], intent: SmartQueryIntent) -> [Movie] {
        let lowerQuery = intent.rawQuery.lowercased()
        
        var scoredList: [(movie: Movie, score: Double)] = []
        
        for movie in movies {
            var score = 0.0
            let movieTitleLower = movie.title.lowercased()
            let overviewLower = movie.overview.lowercased()
            
            // Direct title or overview match
            if movieTitleLower.contains(lowerQuery) {
                score += 50.0
            } else {
                let words = lowerQuery.components(separatedBy: .whitespacesAndNewlines)
                for word in words where word.count > 2 {
                    if movieTitleLower.contains(word) {
                        score += 15.0
                    }
                    if overviewLower.contains(word) {
                        score += 5.0
                    }
                }
            }
            
            // Genre match
            let movieGenreIds = Set(movie.genres.map { $0.id })
            for targetGenre in intent.targetGenres {
                if movieGenreIds.contains(targetGenre.id) {
                    score += 20.0
                }
            }
            
            // Actor or director match
            if let targetPerson = intent.targetActorOrDirector {
                let castMatches = movie.cast.contains { $0.name.lowercased().contains(targetPerson) }
                let directorMatches = movie.directors.contains { $0.name.lowercased().contains(targetPerson) }
                if castMatches || directorMatches {
                    score += 35.0
                }
            }
            
            // Duration filter
            if let maxDuration = intent.maxDurationMinutes {
                if let movieDuration = movie.runtimeMinutes {
                    if movieDuration <= maxDuration {
                        score += 15.0
                    } else {
                        score -= 20.0 // penalty for exceeding desired short length
                    }
                }
            }
            
            // Rating constraint
            if let minRating = intent.minRating {
                if movie.rating >= minRating {
                    score += 15.0
                }
            } else {
                // Baseline quality boost
                score += movie.rating * 1.5
            }
            
            // Similar movie keyword boost (Interstellar, Dune, Oppenheimer, etc.)
            if intent.moodKeywords.contains("interstellar") {
                if movie.directors.contains(where: { $0.name.lowercased().contains("nolan") }) {
                    score += 30.0
                }
                if movie.genres.contains(where: { $0.name.lowercased().contains("sci-fi") }) {
                    score += 20.0
                }
            }
            
            if score > 5.0 {
                scoredList.append((movie, score))
            }
        }
        
        scoredList.sort { $0.score > $1.score }
        return scoredList.map { $0.movie }
    }
}
