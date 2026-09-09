import Foundation

/// Repository protocol abstracting movie reviews and rating operations (AGENTS.md Section 5).
public protocol ReviewRepository: Sendable {
    /// Retrieves all reviews for a given movie.
    func getReviews(movieId: String) async throws -> [Review]
    
    /// Retrieves current user's review for a given movie if one exists.
    func getUserReview(movieId: String, userId: String) async throws -> Review?
    
    /// Submits a brand new review for a movie.
    func submitReview(
        movieId: String,
        userId: String,
        authorName: String,
        authorAvatarURL: URL?,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review
    
    /// Updates an existing review.
    func updateReview(
        reviewId: String,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws -> Review
    
    /// Deletes a review by its ID.
    func deleteReview(reviewId: String) async throws
    
    /// Toggles like status for a review.
    func toggleLike(reviewId: String, userId: String) async throws -> Review
    
    /// Reports an offensive review.
    func reportReview(reviewId: String, reason: String) async throws
}
