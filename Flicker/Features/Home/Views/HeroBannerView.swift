import SwiftUI
import Combine

/// Hero featured movie carousel with swipeable paging, cinematic full-bleed backdrop, gradient fade, page indicators, and action buttons.
public struct HeroBannerView: View {
    private let movies: [Movie]
    private let isMovieInWatchlist: (String) -> Bool
    private let onPlayAction: (Movie) -> Void
    private let onInfoAction: (Movie) -> Void
    private let onWatchlistToggle: (Movie) -> Void
    
    @State private var currentIndex: Int = 0
    private let timer = Timer.publish(every: 6.0, on: .main, in: .common).autoconnect()
    
    // Multi-movie carousel initializer
    public init(
        movies: [Movie],
        isMovieInWatchlist: @escaping (String) -> Bool = { _ in false },
        onPlayAction: @escaping (Movie) -> Void,
        onInfoAction: @escaping (Movie) -> Void,
        onWatchlistToggle: @escaping (Movie) -> Void
    ) {
        self.movies = movies
        self.isMovieInWatchlist = isMovieInWatchlist
        self.onPlayAction = onPlayAction
        self.onInfoAction = onInfoAction
        self.onWatchlistToggle = onWatchlistToggle
    }
    
    // Single-movie convenience initializer (backward compatibility)
    public init(
        movie: Movie,
        isInWatchlist: Bool = false,
        onPlayAction: @escaping () -> Void,
        onInfoAction: @escaping () -> Void,
        onWatchlistToggle: @escaping () -> Void
    ) {
        self.movies = [movie]
        self.isMovieInWatchlist = { _ in isInWatchlist }
        self.onPlayAction = { _ in onPlayAction() }
        self.onInfoAction = { _ in onInfoAction() }
        self.onWatchlistToggle = { _ in onWatchlistToggle() }
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                if movies.isEmpty {
                    FlickerColors.surfaceCard
                        .frame(height: 500)
                } else if movies.count == 1, let movie = movies.first {
                    heroSlide(movie: movie, width: geometry.size.width)
                } else {
                    TabView(selection: $currentIndex) {
                        ForEach(Array(movies.enumerated()), id: \.element.id) { index, movie in
                            heroSlide(movie: movie, width: geometry.size.width)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .onReceive(timer) { _ in
                        guard movies.count > 1 else { return }
                        withAnimation(.easeInOut(duration: 0.5)) {
                            currentIndex = (currentIndex + 1) % movies.count
                        }
                    }
                    
                    // Stationary Page Indicator at bottom
                    HStack(spacing: 6) {
                        ForEach(0..<movies.count, id: \.self) { index in
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    currentIndex = index
                                }
                            } label: {
                                Capsule()
                                    .fill(index == currentIndex ? FlickerColors.brandPrimary : Color.white.opacity(0.35))
                                    .frame(width: index == currentIndex ? 20 : 6, height: 6)
                                    .animation(.spring(response: 0.35, dampingFraction: 0.7), value: currentIndex)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Slide \(index + 1) of \(movies.count)")
                        }
                    }
                    .padding(.bottom, FlickerSpacing.small)
                }
            }
        }
        .frame(height: 500)
    }
    
    private func heroSlide(movie: Movie, width: CGFloat) -> some View {
        ZStack(alignment: .bottomLeading) {
            // Backdrop Image
            if let backdropURL = movie.backdropURL {
                FlickerAsyncImage(
                    url: backdropURL,
                    contentMode: .fill,
                    placeholder: {
                        FlickerSkeleton(.backdrop(height: 500))
                    },
                    failure: {
                        FlickerColors.surfaceCard
                            .frame(height: 500)
                    }
                )
                .frame(width: width, height: 500)
                .clipped()
            } else {
                FlickerColors.surfaceCard
                    .frame(width: width, height: 500)
            }
            
            // Multiple Gradient Overlays for Cinematic Depth & Text Legibility
            VStack {
                // Top vignette for navigation bar readability
                LinearGradient(
                    gradient: Gradient(colors: [
                        FlickerColors.backgroundPrimary.opacity(0.85),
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
            .frame(width: width, height: 500)
            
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
                HStack(spacing: FlickerSpacing.small) {
                    // Watch button
                    FlickerButton(
                        title: "Watch Now",
                        icon: FlickerIcons.play,
                        style: .primary,
                        size: .medium,
                        action: { onPlayAction(movie) }
                    )
                    
                    // More Info button
                    FlickerButton(
                        title: "More Info",
                        icon: FlickerIcons.info,
                        style: .secondary,
                        size: .medium,
                        action: { onInfoAction(movie) }
                    )
                    
                    // Quick Watchlist toggle button
                    FlickerButton(
                        icon: isMovieInWatchlist(movie.id) ? FlickerIcons.watchlistRemove : FlickerIcons.watchlistAdd,
                        style: .iconOnly,
                        size: .medium,
                        action: { onWatchlistToggle(movie) }
                    )
                }
                .padding(.top, FlickerSpacing.xxSmall)
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.bottom, movies.count > 1 ? FlickerSpacing.xxLarge : FlickerSpacing.large)
        }
        .frame(width: width, height: 500)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HeroBannerView(
            movies: [MockData.dunePartTwo, MockData.oppenheimer, MockData.interstellar],
            isMovieInWatchlist: { _ in true },
            onPlayAction: { _ in },
            onInfoAction: { _ in },
            onWatchlistToggle: { _ in }
        )
    }
}
