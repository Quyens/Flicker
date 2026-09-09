import SwiftUI

/// Dedicated screen browsing all audience reviews for a movie with sorting filters and actions.
public struct AllReviewsView: View {
    @State private var viewModel: ReviewsViewModel
    
    public init(movieId: String, movieTitle: String) {
        self._viewModel = State(initialValue: ReviewsViewModel(movieId: movieId, movieTitle: movieTitle))
    }
    
    public var body: some View {
        ZStack(alignment: .bottomTrailing) {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Sorting Pills Bar
                sortingBar
                    .padding(.vertical, FlickerSpacing.small)
                
                ScrollView {
                    VStack(spacing: FlickerSpacing.medium) {
                        switch viewModel.state {
                        case .idle, .loading:
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                                .frame(maxWidth: .infinity, minHeight: 200)
                        case .loaded(let reviews, _):
                            LazyVStack(spacing: FlickerSpacing.small) {
                                ForEach(reviews) { review in
                                    ReviewCardView(
                                        review: review,
                                        isCurrentUser: review.id == viewModel.userReview?.id,
                                        onToggleLike: {
                                            Task { await viewModel.toggleLike(for: review) }
                                        },
                                        onEdit: {
                                            viewModel.reviewToEdit = review
                                            viewModel.isWriteReviewSheetPresented = true
                                        },
                                        onDelete: {
                                            Task { await viewModel.deleteReview(reviewId: review.id) }
                                        },
                                        onReport: {
                                            viewModel.reviewToReport = review
                                            viewModel.isReportAlertPresented = true
                                        }
                                    )
                                }
                            }
                        case .empty:
                            FlickerEmptyState(
                                icon: "bubble.left.and.bubble.right",
                                title: "No Reviews Yet",
                                message: "Be the first to share an in-depth review of \(viewModel.movieTitle) with the Flicker community."
                            )
                            .padding(.top, 40)
                        case .error(let message):
                            FlickerErrorView(message: message) {
                                Task { await viewModel.loadReviews() }
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                    .padding(.bottom, 100)
                }
                .refreshable {
                    await viewModel.loadReviews()
                }
            }
            
            // Floating Write Review Button
            Button {
                if let existing = viewModel.userReview {
                    viewModel.reviewToEdit = existing
                }
                viewModel.isWriteReviewSheetPresented = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: viewModel.userReview == nil ? "square.and.pencil" : "pencil")
                        .font(.system(size: 14, weight: .bold))
                    Text(viewModel.userReview == nil ? "Write Review" : "Edit Review")
                        .font(FlickerTypography.bodySmall.weight(.bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .flickerShadow(FlickerShadows.card)
            }
            .buttonStyle(.plain)
            .padding(FlickerSpacing.large)
        }
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $viewModel.isWriteReviewSheetPresented) {
            WriteReviewSheet(
                movieTitle: viewModel.movieTitle,
                existingReview: viewModel.reviewToEdit ?? viewModel.userReview
            ) { rating, title, content, spoilers in
                if let existing = viewModel.reviewToEdit {
                    try await viewModel.updateReview(
                        reviewId: existing.id,
                        rating: rating,
                        title: title,
                        content: content,
                        containsSpoilers: spoilers
                    )
                } else {
                    try await viewModel.submitReview(
                        rating: rating,
                        title: title,
                        content: content,
                        containsSpoilers: spoilers
                    )
                }
            }
        }
        .alert("Report Review", isPresented: $viewModel.isReportAlertPresented) {
            Button("Spoiler", role: .destructive) {
                Task { await viewModel.reportReview(reason: "Contains unmasked spoilers") }
            }
            Button("Offensive Language", role: .destructive) {
                Task { await viewModel.reportReview(reason: "Inappropriate language") }
            }
            Button("Spam", role: .destructive) {
                Task { await viewModel.reportReview(reason: "Spam content") }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Why would you like to report this review?")
        }
        .task {
            await viewModel.loadReviews()
        }
    }
    
    // MARK: - Sorting Bar
    
    private var sortingBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: FlickerSpacing.xSmall) {
                ForEach(ReviewSortOption.allCases) { option in
                    Button {
                        viewModel.sortBy = option
                    } label: {
                        Text(option.rawValue)
                            .font(FlickerTypography.caption.weight(.bold))
                            .foregroundColor(viewModel.sortBy == option ? .white : FlickerColors.textSecondary)
                            .padding(.horizontal, FlickerSpacing.medium)
                            .padding(.vertical, 7)
                            .background(
                                viewModel.sortBy == option
                                ? FlickerColors.brandPrimary
                                : FlickerColors.surfaceCard
                            )
                            .clipShape(Capsule())
                            .overlay(
                                Capsule()
                                    .stroke(
                                        viewModel.sortBy == option ? Color.clear : FlickerColors.borderSubtle,
                                        lineWidth: 1
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, FlickerSpacing.medium)
        }
    }
}
