import Foundation

/// Use case to fetch community reviews for a movie.
public final class GetMovieReviewsUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(movieId: String) async throws -> [Review] {
        try await repository.getReviews(movieId: movieId)
    }
}

/// Use case to fetch the current user's review for a movie if existing.
public final class GetUserReviewUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(movieId: String, userId: String) async throws -> Review? {
        try await repository.getUserReview(movieId: movieId, userId: userId)
    }
}

/// Use case to submit a new review.
public final class SubmitReviewUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(
        movieId: String,
        userId: String,
        authorName: String,
        authorAvatarURL: URL?,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review {
        try await repository.submitReview(
            movieId: movieId,
            userId: userId,
            authorName: authorName,
            authorAvatarURL: authorAvatarURL,
            rating: rating,
            title: title,
            content: content,
            containsSpoilers: containsSpoilers
        )
    }
}

/// Use case to update an existing review.
public final class UpdateReviewUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(
        reviewId: String,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review {
        try await repository.updateReview(
            reviewId: reviewId,
            rating: rating,
            title: title,
            content: content,
            containsSpoilers: containsSpoilers
        )
    }
}

/// Use case to delete a review.
public final class DeleteReviewUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(reviewId: String) async throws {
        try await repository.deleteReview(reviewId: reviewId)
    }
}

/// Use case to toggle like on a review.
public final class ToggleReviewLikeUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(reviewId: String, userId: String) async throws -> Review {
        try await repository.toggleLike(reviewId: reviewId, userId: userId)
    }
}

/// Use case to report an inappropriate review.
public final class ReportReviewUseCase: Sendable {
    private let repository: ReviewRepository
    
    public init(repository: ReviewRepository) {
        self.repository = repository
    }
    
    public func execute(reviewId: String, reason: String) async throws {
        try await repository.reportReview(reviewId: reviewId, reason: reason)
    }
}
