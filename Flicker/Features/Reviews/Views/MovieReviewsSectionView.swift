import SwiftUI

/// Section displaying audience rating breakdown and top reviews embedded in MovieDetailView.
public struct MovieReviewsSectionView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: ReviewsViewModel
    
    public init(movieId: String, movieTitle: String) {
        self._viewModel = State(initialValue: ReviewsViewModel(movieId: movieId, movieTitle: movieTitle))
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            // Header Row
            HStack {
                Text("Audience Reviews")
                    .font(FlickerTypography.titleMedium)
                    .foregroundColor(FlickerColors.textPrimary)
                
                Spacer()
                
                Button {
                    if let existing = viewModel.userReview {
                        viewModel.reviewToEdit = existing
                    }
                    viewModel.isWriteReviewSheetPresented = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: viewModel.userReview == nil ? "square.and.pencil" : "pencil")
                            .font(.system(size: 12, weight: .bold))
                        Text(viewModel.userReview == nil ? "Write Review" : "Edit Review")
                            .font(FlickerTypography.caption.weight(.bold))
                    }
                    .foregroundColor(FlickerColors.brandPrimary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(FlickerColors.brandPrimary.opacity(0.12))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, FlickerSpacing.large)
            
            // Content according to ReviewState
            switch viewModel.state {
            case .idle, .loading:
                ProgressView()
                    .tint(FlickerColors.brandPrimary)
                    .frame(maxWidth: .infinity, minHeight: 100)
            case .loaded(let reviews, let summary):
                VStack(spacing: FlickerSpacing.medium) {
                    // Rating breakdown card
                    ratingSummaryCard(summary)
                    
                    // Top 2 Reviews
                    VStack(spacing: FlickerSpacing.small) {
                        ForEach(reviews.prefix(2)) { review in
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
                    
                    // View All Reviews Button
                    if reviews.count > 2 {
                        Button {
                            router.navigate(to: .movieReviews(movieId: viewModel.movieId, movieTitle: viewModel.movieTitle))
                        } label: {
                            HStack {
                                Text("View All \(reviews.count) Reviews")
                                    .font(FlickerTypography.bodySmall.weight(.semibold))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .bold))
                            }
                            .foregroundColor(FlickerColors.brandPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                            .overlay(
                                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
                
            case .empty:
                VStack(spacing: FlickerSpacing.small) {
                    Text("No reviews yet")
                        .font(FlickerTypography.bodyMedium.weight(.bold))
                        .foregroundColor(FlickerColors.textPrimary)
                    Text("Be the first one to share your thoughts on this title!")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(FlickerSpacing.large)
                .background(FlickerColors.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                .padding(.horizontal, FlickerSpacing.large)
                
            case .error(let message):
                Text(message)
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.error)
                    .padding(.horizontal, FlickerSpacing.large)
            }
        }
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
    
    // MARK: - Rating Summary Card
    
    private func ratingSummaryCard(_ summary: MovieRatingSummary) -> some View {
        HStack(spacing: FlickerSpacing.large) {
            // Left: Big Rating Number & Stars
            VStack(spacing: 4) {
                Text(String(format: "%.1f", summary.averageRating))
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundColor(FlickerColors.textPrimary)
                
                HStack(spacing: 3) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= Int(summary.averageRating.rounded()) ? "star.fill" : "star")
                            .font(.system(size: 10))
                            .foregroundColor(FlickerColors.brandSecondary)
                    }
                }
                
                Text("\(summary.totalReviewsCount) reviews")
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.textTertiary)
            }
            .frame(width: 90)
            
            Divider().background(FlickerColors.divider)
            
            // Right: Horizontal Bars (5★ to 1★)
            VStack(spacing: 4) {
                ForEach((1...5).reversed(), id: \.self) { star in
                    let ratio = summary.distribution[star, default: 0.0]
                    HStack(spacing: 6) {
                        Text("\(star)★")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(FlickerColors.textTertiary)
                            .frame(width: 20, alignment: .trailing)
                        
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(FlickerColors.surfaceGlass)
                                    .frame(height: 5)
                                
                                Capsule()
                                    .fill(FlickerColors.brandSecondary)
                                    .frame(width: max(0, geo.size.width * CGFloat(ratio)), height: 5)
                            }
                        }
                        .frame(height: 5)
                    }
                }
            }
        }
        .padding(FlickerSpacing.medium)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
}
