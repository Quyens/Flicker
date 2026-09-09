import Foundation

/// Swift Concurrency Actor providing persistent storage for movie reviews and community feedback.
public actor UserDefaultsReviewRepository: ReviewRepository {
    private let userDefaults: UserDefaults
    private static let storageKey = "flicker_movie_reviews_v1"
    private var reviewsMap: [String: [Review]] = [:] // movieId -> [Review]
    private var reportedReviews: Set<String> = []
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let data = userDefaults.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode([String: [Review]].self, from: data) {
            self.reviewsMap = decoded
        } else {
            let samples = Self.makeSampleReviews()
            self.reviewsMap = samples
            if let encoded = try? JSONEncoder().encode(samples) {
                userDefaults.set(encoded, forKey: Self.storageKey)
            }
        }
        self.reportedReviews = []
    }
    
    // MARK: - ReviewRepository
    
    public func getReviews(movieId: String) async throws -> [Review] {
        let list = reviewsMap[movieId] ?? []
        // Filter out reported reviews for safety
        return list.filter { !reportedReviews.contains($0.id) }
                   .sorted { $0.createdAt > $1.createdAt }
    }
    
    public func getUserReview(movieId: String, userId: String) async throws -> Review? {
        let list = reviewsMap[movieId] ?? []
        return list.first { $0.userId == userId }
    }
    
    public func submitReview(
        movieId: String,
        userId: String,
        authorName: String,
        authorAvatarURL: URL?,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review {
        var currentReviews = reviewsMap[movieId] ?? []
        
        // Remove existing user review if resubmitted
        currentReviews.removeAll { $0.userId == userId }
        
        let newReview = Review(
            id: UUID().uuidString,
            movieId: movieId,
            userId: userId,
            authorName: authorName,
            authorAvatarURL: authorAvatarURL,
            rating: rating,
            title: title,
            content: content,
            createdAt: Date(),
            updatedAt: nil,
            likesCount: 0,
            isLikedByCurrentUser: false,
            containsSpoilers: containsSpoilers
        )
        
        currentReviews.insert(newReview, at: 0)
        reviewsMap[movieId] = currentReviews
        persistToStorage()
        AppLogger.ui.info("Saved review '\(title)' for movie \(movieId)")
        return newReview
    }
    
    public func updateReview(
        reviewId: String,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review {
        for (movieId, var reviews) in reviewsMap {
            if let index = reviews.firstIndex(where: { $0.id == reviewId }) {
                var review = reviews[index]
                review.rating = rating
                review.title = title
                review.content = content
                review.containsSpoilers = containsSpoilers
                review.updatedAt = Date()
                reviews[index] = review
                reviewsMap[movieId] = reviews
                persistToStorage()
                return review
            }
        }
        throw ReviewError.reviewNotFound
    }
    
    public func deleteReview(reviewId: String) async throws {
        for (movieId, var reviews) in reviewsMap {
            if let index = reviews.firstIndex(where: { $0.id == reviewId }) {
                reviews.remove(at: index)
                reviewsMap[movieId] = reviews
                persistToStorage()
                return
            }
        }
    }
    
    public func toggleLike(reviewId: String, userId: String) async throws -> Review {
        for (movieId, var reviews) in reviewsMap {
            if let index = reviews.firstIndex(where: { $0.id == reviewId }) {
                var review = reviews[index]
                if review.isLikedByCurrentUser {
                    review.isLikedByCurrentUser = false
                    review.likesCount = max(0, review.likesCount - 1)
                } else {
                    review.isLikedByCurrentUser = true
                    review.likesCount += 1
                }
                reviews[index] = review
                reviewsMap[movieId] = reviews
                persistToStorage()
                return review
            }
        }
        throw ReviewError.reviewNotFound
    }
    
    public func reportReview(reviewId: String, reason: String) async throws {
        reportedReviews.insert(reviewId)
        AppLogger.ui.notice("Reported review \(reviewId) with reason: \(reason)")
    }
    
    // MARK: - Persistence
    
    private func persistToStorage() {
        do {
            let data = try JSONEncoder().encode(reviewsMap)
            userDefaults.set(data, forKey: Self.storageKey)
        } catch {
            AppLogger.database.error("Failed to encode reviews: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Sample Seed
    
    private static func makeSampleReviews() -> [String: [Review]] {
        let duneReviews: [Review] = [
            Review(
                id: "rev_dune_1",
                movieId: "m_dune2",
                userId: "user_marcus",
                authorName: "Marcus Vance",
                authorAvatarURL: URL(string: "https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150"),
                rating: 5.0,
                title: "A towering sci-fi masterpiece of our generation",
                content: "Denis Villeneuve has delivered one of the greatest sci-fi spectacles in cinematic history. The desert worm sequences and sound design alone give chills. Timothée Chalamet's transition is hypnotic.",
                createdAt: Date().addingTimeInterval(-86400 * 3),
                likesCount: 142,
                isLikedByCurrentUser: false,
                containsSpoilers: false
            ),
            Review(
                id: "rev_dune_2",
                movieId: "m_dune2",
                userId: "user_elena",
                authorName: "Elena Rostova",
                authorAvatarURL: URL(string: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150"),
                rating: 4.5,
                title: "Visual perfection and rhythmic tension",
                content: "Greig Fraser's cinematography is unmatched. Every frame is a Renaissance painting. Austin Butler as Feyd-Rautha completely steals every scene he is in.",
                createdAt: Date().addingTimeInterval(-86400 * 5),
                likesCount: 89,
                isLikedByCurrentUser: true,
                containsSpoilers: false
            )
        ]
        
        let oppenheimerReviews: [Review] = [
            Review(
                id: "rev_opp_1",
                movieId: "m_oppenheimer",
                userId: "user_chris",
                authorName: "Christopher Thorne",
                authorAvatarURL: URL(string: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150"),
                rating: 5.0,
                title: "Pure cinematic intensity at the absolute peak of craft",
                content: "Cillian Murphy gives the performance of a lifetime. The Trinity test sequence using complete silence before the shockwave was a stroke of genius.",
                createdAt: Date().addingTimeInterval(-86400 * 7),
                likesCount: 210,
                isLikedByCurrentUser: false,
                containsSpoilers: false
            )
        ]
        
        let interstellarReviews: [Review] = [
            Review(
                id: "rev_int_1",
                movieId: "m_interstellar",
                userId: "user_david",
                authorName: "David Zhang",
                authorAvatarURL: URL(string: "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150"),
                rating: 5.0,
                title: "Transcends cinema itself",
                content: "\"Love is the one thing we're capable of perceiving that transcends dimensions of time and space.\" Still brings tears after ten viewings. Hans Zimmer's organ score is eternal.",
                createdAt: Date().addingTimeInterval(-86400 * 12),
                likesCount: 340,
                isLikedByCurrentUser: true,
                containsSpoilers: false
            )
        ]
        
        var map: [String: [Review]] = [:]
        map["m_dune2"] = duneReviews
        map["m_oppenheimer"] = oppenheimerReviews
        map["m_interstellar"] = interstellarReviews
        return map
    }
}

public enum ReviewError: LocalizedError, Sendable {
    case reviewNotFound
    case unauthenticated
    case invalidContent
    
    public var errorDescription: String? {
        switch self {
        case .reviewNotFound: return "Review could not be found."
        case .unauthenticated: return "Please sign in to write or manage reviews."
        case .invalidContent: return "Review must have a valid rating, title and description."
        }
    }
}
