import SwiftUI

/// Flicker Home discovery screen assembling Hero, Continue Watching, Trending, Popular, and Genres (PHASE 3).
public struct HomeView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: HomeViewModel
    
    public init(viewModel: HomeViewModel? = nil) {
        let defaultViewModel = viewModel ?? HomeViewModel(
            getHomeFeedUseCase: DefaultGetHomeFeedUseCase(
                movieRepository: AppContainer.shared.movieRepository,
                historyRepository: AppContainer.shared.historyRepository
            ),
            watchlistRepository: AppContainer.shared.watchlistRepository
        )
        _viewModel = State(initialValue: defaultViewModel)
    }
    
    public var body: some View {
        ZStack(alignment: .top) {
            // Dark base background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            // Content according to explicit state
            switch viewModel.state {
            case .idle, .loading:
                HomeSkeletonView()
                
            case .empty:
                FlickerEmptyState(
                    icon: FlickerIcons.emptyList,
                    title: "No Content Available",
                    message: "There are currently no movies available to discover. Please check back later.",
                    actionTitle: "Refresh Feed"
                ) {
                    Task { await viewModel.loadFeed() }
                }
                
            case .error(let message):
                FlickerErrorView(
                    title: "Unable to Load Feed",
                    message: message
                ) {
                    Task { await viewModel.loadFeed() }
                }
                
            case .loaded(let data):
                loadedFeedView(data: data)
            }
            
            // Floating Top Header Bar with Network Status
            VStack(spacing: FlickerSpacing.xSmall) {
                topHeaderBar
                FlickerNetworkBanner()
            }
        }
        .task {
            await viewModel.loadFeed()
        }
        .onAppear {
            PerformanceTracker.shared.recordFirstScreenRendered()
            Task {
                await viewModel.refreshContinueWatching()
            }
        }
    }
    
    // MARK: - Loaded Feed View
    @ViewBuilder
    private func loadedFeedView(data: HomeFeedData) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: FlickerSpacing.xLarge) {
                // 3.1 Hero Banner Carousel (Swipeable featured movies)
                if !data.featuredMovies.isEmpty {
                    HeroBannerView(
                        movies: data.featuredMovies,
                        isMovieInWatchlist: { movieId in
                            viewModel.isInWatchlist(movieId)
                        },
                        onPlayAction: { movie in
                            router.navigate(to: .player(id: movie.id))
                        },
                        onInfoAction: { movie in
                            router.navigate(to: .movieDetail(id: movie.id))
                        },
                        onWatchlistToggle: { movie in
                            Task { await viewModel.toggleWatchlist(for: movie) }
                        }
                    )
                }
                
                // 3.2 Continue Watching
                if !data.continueWatching.isEmpty {
                    ContinueWatchingRow(
                        items: data.continueWatching,
                        onResumeAction: { historyItem in
                            router.navigate(to: .player(id: historyItem.movieId))
                        },
                        onRemoveAction: { historyItem in
                            Task {
                                await viewModel.removeFromContinueWatching(movieId: historyItem.movieId)
                            }
                        }
                    )
                }
                
                // Smart Recommendations Quick Banner
                Button(action: { router.navigate(to: .recommendations) }) {
                    HStack(spacing: FlickerSpacing.medium) {
                        ZStack {
                            Circle()
                                .fill(FlickerColors.brandPrimary.opacity(0.15))
                                .frame(width: 44, height: 44)
                            Image(systemName: "sparkles")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(FlickerColors.brandPrimary)
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: FlickerSpacing.xxSmall) {
                                Text("Gợi Ý Cho Bạn")
                                    .font(FlickerTypography.titleSmall)
                                    .foregroundColor(FlickerColors.textPrimary)
                                
                                Text("AI & GU PHIM")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(FlickerColors.brandPrimary)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(FlickerColors.brandPrimary.opacity(0.15))
                                    .cornerRadius(4)
                            }
                            
                            Text("Xem các phim được cá nhân hóa theo gu xem của bạn")
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textSecondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(FlickerColors.textTertiary)
                    }
                    .padding(FlickerSpacing.medium)
                    .background(
                        LinearGradient(
                            colors: [
                                FlickerColors.surfaceCard,
                                FlickerColors.surfaceCard.opacity(0.6)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(FlickerRadius.medium)
                    .overlay(
                        RoundedRectangle(cornerRadius: FlickerRadius.medium)
                            .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                    )
                    .padding(.horizontal, FlickerSpacing.large)
                }
                
                // 3.5 Genres Browser Filter
                if !data.genres.isEmpty {
                    GenreFilterRow(
                        genres: data.genres,
                        selectedGenre: viewModel.selectedGenre,
                        onSelectGenre: { genre in
                            viewModel.selectGenre(genre)
                        }
                    )
                }
                
                // Filtered or standard lists
                let trendingList = filterMovies(data.trendingMovies)
                let popularList = filterMovies(data.popularMovies)
                
                // 3.3 Trending Movies
                MovieSectionRow(
                    title: viewModel.selectedGenre != nil ? "Trending in \(viewModel.selectedGenre!.name)" : "Trending Now",
                    badgeText: viewModel.selectedGenre == nil ? "Hot" : nil,
                    movies: trendingList,
                    onMovieSelected: { movie in
                        router.navigate(to: .movieDetail(id: movie.id))
                    },
                    onSeeAllAction: {
                        router.navigate(to: .discovery(category: .trending))
                    }
                )
                
                // 3.4 Popular Movies
                MovieSectionRow(
                    title: "Popular on Flicker",
                    movies: popularList,
                    onMovieSelected: { movie in
                        router.navigate(to: .movieDetail(id: movie.id))
                    },
                    onSeeAllAction: {
                        router.navigate(to: .discovery(category: .topRated))
                    }
                )
            }
            .padding(.bottom, FlickerSpacing.xxLarge)
        }
        .refreshable {
            await viewModel.refreshFeed()
        }
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - Header Bar
    private var topHeaderBar: some View {
        HStack(spacing: FlickerSpacing.small) {
            // Brand Logo & Title
            HStack(spacing: FlickerSpacing.xxSmall) {
                Image(systemName: "film.stack.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(FlickerColors.brandPrimary)
                
                Text("FLICKER")
                    .font(FlickerTypography.titleMedium.weight(.black))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
            
            Spacer()
            
            // Search Icon
            Button(action: { router.navigate(to: .search) }) {
                Image(systemName: FlickerIcons.search)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Search")
            
            // Watchlist Icon
            Button(action: { router.navigate(to: .watchlist) }) {
                Image(systemName: FlickerIcons.watchlist)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Watchlist")
            
            // Notifications Icon with Dot
            Button(action: { router.navigate(to: .notifications) }) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(FlickerColors.textPrimary)
                        .frame(width: 36, height: 36)
                        .background(FlickerColors.surfaceGlass)
                        .clipShape(Circle())
                    
                    Circle()
                        .fill(FlickerColors.brandPrimary)
                        .frame(width: 8, height: 8)
                        .offset(x: -2, y: 2)
                }
            }
            .accessibilityLabel("Notifications")
            
            // Profile Icon
            Button(action: { router.navigate(to: .profile) }) {
                Image(systemName: FlickerIcons.profile)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Profile")
        }
        .padding(.horizontal, FlickerSpacing.large)
        .padding(.top, FlickerSpacing.small)
        .padding(.bottom, FlickerSpacing.small)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [
                    FlickerColors.backgroundPrimary,
                    FlickerColors.backgroundPrimary.opacity(0.85),
                    Color.clear
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .top)
        )
    }
    
    private func filterMovies(_ list: [Movie]) -> [Movie] {
        guard let selectedGenre = viewModel.selectedGenre else { return list }
        return list.filter { movie in
            movie.genres.contains { $0.id == selectedGenre.id }
        }
    }
}

#Preview {
    HomeView()
        .environment(NavigationRouter())
}
