import SwiftUI

/// Complete Movie Information screen assembling Backdrop, Poster, Synopsis, Cast, Director, Trailer, and Similar Movies (PHASE 5).
public struct MovieDetailView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: MovieDetailViewModel
    @State private var isQualitySheetPresented: Bool = false
    
    public init(movieId: String, viewModel: MovieDetailViewModel? = nil) {
        let defaultViewModel = viewModel ?? MovieDetailViewModel(
            movieId: movieId,
            getMovieDetailUseCase: DefaultGetMovieDetailUseCase(
                movieRepository: AppContainer.shared.movieRepository
            ),
            watchlistRepository: AppContainer.shared.watchlistRepository
        )
        _viewModel = State(initialValue: defaultViewModel)
    }
    
    public var body: some View {
        ZStack(alignment: .top) {
            // Deep base background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            // Content by explicit state
            switch viewModel.state {
            case .idle, .loading:
                MovieDetailSkeletonView()
                
            case .error(let message):
                FlickerErrorView(
                    title: "Movie Unavailable",
                    message: message
                ) {
                    Task { await viewModel.loadDetail() }
                }
                
            case .loaded(let data):
                loadedDetailView(movie: data.movie, similar: data.similarMovies)
                    .sheet(isPresented: $isQualitySheetPresented) {
                        QualitySelectionSheet(movie: data.movie) { quality in
                            Task {
                                _ = try? await AppContainer.shared.downloadRepository.startDownload(movie: data.movie, quality: quality)
                            }
                        }
                    }
            }
            
            // Floating Top Navigation Bar
            floatingTopBar
        }
        .task {
            await viewModel.loadDetail()
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Loaded Content
    @ViewBuilder
    private func loadedDetailView(movie: Movie, similar: [Movie]) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: FlickerSpacing.xxLarge) {
                // 1. Header (Backdrop, Poster, Title, Meta, Actions)
                MovieDetailHeaderView(
                    movie: movie,
                    isInWatchlist: viewModel.isInWatchlist,
                    onWatchAction: {
                        router.navigate(to: .player(id: movie.id))
                    },
                    onWatchlistToggle: {
                        Task { await viewModel.toggleWatchlist() }
                    },
                    onShareAction: {
                        shareMovie(movie)
                    },
                    onDownloadAction: {
                        isQualitySheetPresented = true
                    }
                )
                
                // 2. Overview / Storyline Section
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    FlickerSectionHeader(title: "Storyline")
                        .padding(.horizontal, FlickerSpacing.large)
                    
                    Text(movie.overview)
                        .font(FlickerTypography.bodyMedium)
                        .foregroundStyle(FlickerColors.textSecondary)
                        .lineSpacing(4)
                        .padding(.horizontal, FlickerSpacing.large)
                }
                
                // 3. Cast & Crew Section
                CastCarouselSection(
                    cast: movie.cast,
                    directors: movie.directors
                )
                
                // 4. Trailer Preview Section
                TrailerSection(
                    backdropURL: movie.backdropURL,
                    title: movie.title,
                    onPlayTrailer: {
                        router.navigate(to: .player(id: movie.id))
                    }
                )
                
                // 5. Similar Movies Carousel
                SimilarMoviesSection(movies: similar) { selectedSimilar in
                    router.navigate(to: .movieDetail(id: selectedSimilar.id))
                }
                
                // 6. Audience Ratings & Reviews Section (Phase 12)
                MovieReviewsSectionView(
                    movieId: movie.id,
                    movieTitle: movie.title
                )
            }
            .padding(.bottom, FlickerSpacing.xxxLarge)
        }
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - Floating Top Bar
    private var floatingTopBar: some View {
        HStack {
            // Back Button
            Button(action: { router.pop() }) {
                Image(systemName: FlickerIcons.chevronLeft)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            }
            .accessibilityLabel("Back to previous screen")
            
            Spacer()
            
            // Watchlist shortcut button
            Button(action: { Task { await viewModel.toggleWatchlist() } }) {
                Image(systemName: viewModel.isInWatchlist ? FlickerIcons.watchlistRemove : FlickerIcons.watchlistAdd)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(viewModel.isInWatchlist ? FlickerColors.brandPrimary : FlickerColors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.15), lineWidth: 1)
                    )
            }
            .accessibilityLabel("Toggle Watchlist")
        }
        .padding(.horizontal, FlickerSpacing.large)
        .padding(.top, FlickerSpacing.medium)
    }
    
    private func shareMovie(_ movie: Movie) {
        let text = "Check out \(movie.title) on Flicker!"
        let activityVC = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

#Preview {
    MovieDetailView(movieId: MockData.dunePartTwo.id)
        .environment(NavigationRouter())
}
