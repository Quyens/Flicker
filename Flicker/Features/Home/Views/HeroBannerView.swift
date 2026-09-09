import SwiftUI

/// Hero featured movie banner with cinematic full-bleed backdrop, gradient fade, and action buttons (ROADMAP 3.1).
public struct HeroBannerView: View {
    private let movie: Movie
    private let isInWatchlist: Bool
    private let onPlayAction: () -> Void
    private let onInfoAction: () -> Void
    private let onWatchlistToggle: () -> Void
    
    public init(
        movie: Movie,
        isInWatchlist: Bool = false,
        onPlayAction: @escaping () -> Void,
        onInfoAction: @escaping () -> Void,
        onWatchlistToggle: @escaping () -> Void
    ) {
        self.movie = movie
        self.isInWatchlist = isInWatchlist
        self.onPlayAction = onPlayAction
        self.onInfoAction = onInfoAction
        self.onWatchlistToggle = onWatchlistToggle
    }
    
    public var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Backdrop Image
            GeometryReader { geometry in
                if let backdropURL = movie.backdropURL {
                    AsyncImage(url: backdropURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geometry.size.width, height: 480)
                                .clipped()
                        case .empty:
                            FlickerSkeleton(.backdrop(height: 480))
                        default:
                            FlickerColors.surfaceCard
                                .frame(height: 480)
                        }
                    }
                } else {
                    FlickerColors.surfaceCard
                        .frame(height: 480)
                }
            }
            .frame(height: 480)
            
            // Multiple Gradient Overlays for Cinematic Depth & Text Legibility
            VStack {
                // Top vignette for navigation bar readability
                LinearGradient(
                    gradient: Gradient(colors: [
                        FlickerColors.backgroundPrimary.opacity(0.8),
                        Color.clear
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 120)
                
                Spacer()
                
                // Bottom cinematic blend fade into background
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.clear,
                        FlickerColors.backgroundPrimary.opacity(0.4),
                        FlickerColors.backgroundPrimary.opacity(0.85),
                        FlickerColors.backgroundPrimary
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 320)
            }
            .frame(height: 480)
            
            // Hero Content (Title, Badges, Overview, Buttons)
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                // Badges row (Featured tag, Rating, Primary Genre, Year)
                HStack(spacing: FlickerSpacing.xSmall) {
                    FlickerBadge(.custom(
                        text: "FEATURED",
                        icon: FlickerIcons.fire,
                        color: FlickerColors.brandPrimary
                    ))
                    
                    FlickerBadge(.rating(score: movie.rating))
                    
                    if let genre = movie.primaryGenreName {
                        FlickerBadge(.genre(name: genre))
                    }
                    
                    Text(movie.releaseYear)
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textTertiary)
                }
                
                // Movie Title
                Text(movie.title)
                    .font(FlickerTypography.displayHero)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .lineLimit(2)
                    .shadow(color: Color.black.opacity(0.6), radius: 6, x: 0, y: 2)
                
                // Overview
                Text(movie.overview)
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
                    .lineLimit(3)
                    .shadow(color: Color.black.opacity(0.8), radius: 4, x: 0, y: 1)
                
                // Buttons Row (Watch Now, More Info, Watchlist Toggle)
                HStack(spacing: FlickerSpacing.medium) {
                    // Watch button
                    FlickerButton(
                        title: "Watch Now",
                        icon: FlickerIcons.play,
                        style: .primary,
                        size: .large,
                        action: onPlayAction
                    )
                    
                    // More Info button
                    FlickerButton(
                        title: "More Info",
                        icon: FlickerIcons.info,
                        style: .secondary,
                        size: .large,
                        action: onInfoAction
                    )
                    
                    // Quick Watchlist toggle button
                    FlickerButton(
                        icon: isInWatchlist ? FlickerIcons.watchlistRemove : FlickerIcons.watchlistAdd,
                        style: .iconOnly,
                        size: .large,
                        action: onWatchlistToggle
                    )
                }
                .padding(.top, FlickerSpacing.xxSmall)
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.bottom, FlickerSpacing.large)
        }
        .frame(height: 480)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HeroBannerView(
            movie: MockData.dunePartTwo,
            isInWatchlist: true,
            onPlayAction: {},
            onInfoAction: {},
            onWatchlistToggle: {}
        )
    }
}
