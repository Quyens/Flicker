import Foundation
import SwiftUI

public enum ReviewSortOption: String, CaseIterable, Identifiable, Sendable {
    case mostHelpful = "Most Helpful"
    case newest = "Newest"
    case highest = "Highest Rating"
    case lowest = "Lowest Rating"
    
    public var id: String { rawValue }
}

/// View model driving the Movie Reviews feature.
@Observable
@MainActor
public final class ReviewsViewModel {
    // MARK: - State
    public private(set) var state: ReviewState = .idle
    public private(set) var userReview: Review?
    public var sortBy: ReviewSortOption = .mostHelpful {
        didSet {
            sortReviews()
        }
    }
    
    public var isWriteReviewSheetPresented: Bool = false
    public var reviewToEdit: Review? = nil
    public var isReportAlertPresented: Bool = false
    public var reviewToReport: Review? = nil
    public var alertMessage: String? = nil
    
    public let movieId: String
    public let movieTitle: String
    
    // MARK: - Private
    private var allReviews: [Review] = []
    private let reviewRepository: ReviewRepository
    private let userRepository: UserRepository
    private let getReviewsUseCase: GetMovieReviewsUseCase
    private let getUserReviewUseCase: GetUserReviewUseCase
    private let submitReviewUseCase: SubmitReviewUseCase
    private let updateReviewUseCase: UpdateReviewUseCase
    private let deleteReviewUseCase: DeleteReviewUseCase
    private let toggleLikeUseCase: ToggleReviewLikeUseCase
    private let reportReviewUseCase: ReportReviewUseCase
    
    // MARK: - Init
    public init(
        movieId: String,
        movieTitle: String,
        reviewRepository: ReviewRepository? = nil,
        userRepository: UserRepository? = nil
    ) {
        self.movieId = movieId
        self.movieTitle = movieTitle
        let resolvedReviewRepo = reviewRepository ?? AppContainer.shared.reviewRepository
        let resolvedUserRepo = userRepository ?? AppContainer.shared.userRepository
        self.reviewRepository = resolvedReviewRepo
        self.userRepository = resolvedUserRepo
        self.getReviewsUseCase = GetMovieReviewsUseCase(repository: resolvedReviewRepo)
        self.getUserReviewUseCase = GetUserReviewUseCase(repository: resolvedReviewRepo)
        self.submitReviewUseCase = SubmitReviewUseCase(repository: resolvedReviewRepo)
        self.updateReviewUseCase = UpdateReviewUseCase(repository: resolvedReviewRepo)
        self.deleteReviewUseCase = DeleteReviewUseCase(repository: resolvedReviewRepo)
        self.toggleLikeUseCase = ToggleReviewLikeUseCase(repository: resolvedReviewRepo)
        self.reportReviewUseCase = ReportReviewUseCase(repository: resolvedReviewRepo)
    }
    
    // MARK: - Actions
    
    public func loadReviews() async {
        state = .loading
        do {
            let currentUser = try? await userRepository.getCurrentUser()
            let reviews = try await getReviewsUseCase.execute(movieId: movieId)
            self.allReviews = reviews
            
            if let user = currentUser {
                self.userReview = try? await getUserReviewUseCase.execute(movieId: movieId, userId: user.id)
            }
            
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to load reviews: \(error.localizedDescription)")
            state = .error(error.localizedDescription)
        }
    }
    
    public func submitReview(
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws {
        let user = (try? await userRepository.getCurrentUser()) ?? User(
            id: "user_guest",
            name: "Movie Lover",
            email: "viewer@cinematic.io",
            subscriptionPlan: .free
        )
        
        let created = try await submitReviewUseCase.execute(
            movieId: movieId,
            userId: user.id,
            authorName: user.name,
            authorAvatarURL: user.avatarURL,
            rating: rating,
            title: title,
            content: content,
            containsSpoilers: containsSpoilers
        )
        
        self.userReview = created
        self.allReviews.removeAll { $0.id == created.id || $0.userId == user.id }
        self.allReviews.insert(created, at: 0)
        self.isWriteReviewSheetPresented = false
        publishLoadedState()
    }
    
    public func updateReview(
        reviewId: String,
        rating: Double,
        title: String,
        content: String,
        containsSpoilers: Bool
    ) async throws {
        let updated = try await updateReviewUseCase.execute(
            reviewId: reviewId,
            rating: rating,
            title: title,
            content: content,
            containsSpoilers: containsSpoilers
        )
        
        if let index = allReviews.firstIndex(where: { $0.id == reviewId }) {
            allReviews[index] = updated
        }
        if userReview?.id == reviewId {
            userReview = updated
        }
        self.reviewToEdit = nil
        self.isWriteReviewSheetPresented = false
        publishLoadedState()
    }
    
    public func deleteReview(reviewId: String) async {
        do {
            try await deleteReviewUseCase.execute(reviewId: reviewId)
            allReviews.removeAll { $0.id == reviewId }
            if userReview?.id == reviewId {
                userReview = nil
            }
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to delete review: \(error.localizedDescription)")
        }
    }
    
    public func toggleLike(for review: Review) async {
        do {
            let userId = (try? await userRepository.getCurrentUser())?.id ?? "guest"
            let updated = try await toggleLikeUseCase.execute(reviewId: review.id, userId: userId)
            if let index = allReviews.firstIndex(where: { $0.id == review.id }) {
                allReviews[index] = updated
            }
            if userReview?.id == review.id {
                userReview = updated
            }
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to toggle like: \(error.localizedDescription)")
        }
    }
    
    public func reportReview(reason: String) async {
        guard let review = reviewToReport else { return }
        do {
            try await reportReviewUseCase.execute(reviewId: review.id, reason: reason)
            allReviews.removeAll { $0.id == review.id }
            reviewToReport = nil
            alertMessage = "Thank you. This review has been reported and hidden."
            publishLoadedState()
        } catch {
            AppLogger.ui.error("Failed to report review: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Helpers
    
    private func sortReviews() {
        switch sortBy {
        case .mostHelpful:
            allReviews.sort { $0.likesCount > $1.likesCount }
        case .newest:
            allReviews.sort { $0.createdAt > $1.createdAt }
        case .highest:
            allReviews.sort { $0.rating > $1.rating }
        case .lowest:
            allReviews.sort { $0.rating < $1.rating }
        }
        publishLoadedState()
    }
    
    private func publishLoadedState() {
        if allReviews.isEmpty {
            state = .empty
        } else {
            let summary = MovieRatingSummary(reviews: allReviews)
            state = .loaded(reviews: allReviews, summary: summary)
        }
    }
}
