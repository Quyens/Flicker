import SwiftUI

/// Header component of Movie Detail featuring large backdrop, poster, title, metadata badges, and action buttons.
public struct MovieDetailHeaderView: View {
    private let movie: Movie
    private let isInWatchlist: Bool
    private let onWatchAction: () -> Void
    private let onWatchlistToggle: () -> Void
    private let onShareAction: () -> Void
    private let onDownloadAction: (() -> Void)?
    
    public init(
        movie: Movie,
        isInWatchlist: Bool,
        onWatchAction: @escaping () -> Void,
        onWatchlistToggle: @escaping () -> Void,
        onShareAction: @escaping () -> Void,
        onDownloadAction: (() -> Void)? = nil
    ) {
        self.movie = movie
        self.isInWatchlist = isInWatchlist
        self.onWatchAction = onWatchAction
        self.onWatchlistToggle = onWatchlistToggle
        self.onShareAction = onShareAction
        self.onDownloadAction = onDownloadAction
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // 1. Large Immersive Backdrop with Gradients
            ZStack(alignment: .bottomLeading) {
                if let backdropURL = movie.backdropURL {
                    AsyncImage(url: backdropURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 340)
                                .clipped()
                        case .empty:
                            FlickerSkeleton(.backdrop(height: 340))
                        default:
                            FlickerColors.surfaceCard
                                .frame(height: 340)
                        }
                    }
                } else {
                    FlickerColors.surfaceCard
                        .frame(height: 340)
                }
                
                // Vignette and Bottom Gradient blend
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        FlickerColors.backgroundPrimary.opacity(0.4),
                        FlickerColors.backgroundPrimary.opacity(0.85),
                        FlickerColors.backgroundPrimary
                    ]),
                    startPoint: .center,
                    endPoint: .bottom
                )
                .frame(height: 340)
            }
            .frame(height: 340)
            
            // 2. Poster & Key Metadata Block (Overlapping layout)
            HStack(alignment: .bottom, spacing: FlickerSpacing.large) {
                // Poster
                FlickerPoster(imageURL: movie.posterURL, title: movie.title)
                    .frame(width: 120)
                    .offset(y: -40)
                    .padding(.bottom, -40)
                
                // Metadata beside poster
                VStack(alignment: .leading, spacing: FlickerSpacing.xxSmall) {
                    Text(movie.title)
                        .font(FlickerTypography.titleLarge)
                        .foregroundStyle(FlickerColors.textPrimary)
                        .lineLimit(2)
                    
                    // Year • Runtime • Rating
                    HStack(spacing: FlickerSpacing.xSmall) {
                        Text(movie.releaseYear)
                            .font(FlickerTypography.bodySmall)
                            .foregroundStyle(FlickerColors.textSecondary)
                        
                        if let runtime = movie.formattedRuntime {
                            Text("•")
                                .foregroundStyle(FlickerColors.textTertiary)
                            Text(runtime)
                                .font(FlickerTypography.bodySmall)
                                .foregroundStyle(FlickerColors.textSecondary)
                        }
                    }
                    
                    // Badges (Rating, 4K, HDR)
                    HStack(spacing: FlickerSpacing.xxSmall) {
                        FlickerBadge(.rating(score: movie.rating))
                        FlickerBadge(.quality(label: "4K UHD"))
                        FlickerBadge(.quality(label: "HDR"))
                    }
                    .padding(.top, FlickerSpacing.xxxSmall)
                }
                
                Spacer()
            }
            .padding(.horizontal, FlickerSpacing.large)
            
            // 3. Genre Tags Row
            if !movie.genres.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: FlickerSpacing.xSmall) {
                        ForEach(movie.genres) { genre in
                            FlickerBadge(.genre(name: genre.name))
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
                .padding(.top, FlickerSpacing.medium)
            }
            
            // 4. Primary Action Buttons (Watch, Watchlist, Share)
            HStack(spacing: FlickerSpacing.medium) {
                // Main Watch button
                FlickerButton(
                    title: "Watch Movie",
                    icon: FlickerIcons.play,
                    style: .primary,
                    size: .large,
                    action: onWatchAction
                )
                
                // Watchlist button
                FlickerButton(
                    title: isInWatchlist ? "In Watchlist" : "Add to List",
                    icon: isInWatchlist ? FlickerIcons.watchlistRemove : FlickerIcons.watchlistAdd,
                    style: .secondary,
                    size: .large,
                    action: onWatchlistToggle
                )
                
                // Download button
                if let onDownloadAction {
                    FlickerButton(
                        icon: FlickerIcons.download,
                        style: .iconOnly,
                        size: .large,
                        action: onDownloadAction
                    )
                }
                
                // Share button
                FlickerButton(
                    icon: FlickerIcons.share,
                    style: .iconOnly,
                    size: .large,
                    action: onShareAction
                )
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.top, FlickerSpacing.large)
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        ScrollView {
            MovieDetailHeaderView(
                movie: MockData.dunePartTwo,
                isInWatchlist: true,
                onWatchAction: {},
                onWatchlistToggle: {},
                onShareAction: {}
            )
        }
    }
}
