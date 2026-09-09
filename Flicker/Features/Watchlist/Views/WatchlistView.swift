import SwiftUI

/// Main Watchlist screen displaying user's saved movies with filtering and sorting (ROADMAP Phase 8).
public struct WatchlistView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: WatchlistViewModel
    
    public init(viewModel: WatchlistViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? WatchlistViewModel())
    }
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Header Bar
                topHeaderBar
                    .padding(.horizontal, FlickerSpacing.large)
                    .padding(.top, FlickerSpacing.small)
                    .padding(.bottom, FlickerSpacing.medium)
                
                // Filter & Sort Bar (only if genres or items exist)
                if !viewModel.availableGenres.isEmpty {
                    WatchlistFilterBar(
                        availableGenres: viewModel.availableGenres,
                        selectedGenreId: $viewModel.selectedGenreId,
                        sortOption: $viewModel.sortOption
                    )
                    .padding(.bottom, FlickerSpacing.medium)
                }
                
                // Content View
                ScrollView(showsIndicators: false) {
                    contentForState
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await viewModel.loadWatchlist()
        }
    }
    
    // MARK: - Top Header Bar
    private var topHeaderBar: some View {
        HStack(spacing: FlickerSpacing.medium) {
            Button(action: { router.pop() }) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Back")
            
            VStack(alignment: .leading, spacing: 2) {
                Text("My Watchlist")
                    .font(FlickerTypography.titleLarge)
                    .foregroundStyle(FlickerColors.textPrimary)
                
                if case .loaded(let items) = viewModel.state {
                    Text("\(items.count) \(items.count == 1 ? "movie" : "movies") saved")
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textTertiary)
                }
            }
            
            Spacer()
            
            // Search shortcut
            Button(action: { router.navigate(to: .search) }) {
                Image(systemName: FlickerIcons.search)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Search")
        }
    }
    
    // MARK: - Content For State
    @ViewBuilder
    private var contentForState: some View {
        switch viewModel.state {
        case .idle, .loading:
            loadingSkeletons
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.top, FlickerSpacing.medium)
            
        case .empty:
            FlickerEmptyState(
                icon: FlickerIcons.watchlist,
                title: "Your Watchlist is Empty",
                message: "Save movies and TV shows to keep track of what you want to watch next.",
                actionTitle: "Explore Movies"
            ) {
                router.pop()
            }
            .padding(.top, FlickerSpacing.xxxLarge)
            
        case .error(let message):
            FlickerErrorView(
                title: "Unable to Load Watchlist",
                message: message
            ) {
                Task { await viewModel.loadWatchlist() }
            }
            .padding(.top, FlickerSpacing.xxxLarge)
            
        case .loaded(let items):
            LazyVStack(spacing: FlickerSpacing.medium) {
                ForEach(items) { item in
                    WatchlistCardView(
                        item: item,
                        onSelect: {
                            router.navigate(to: .movieDetail(id: item.movie.id))
                        },
                        onRemove: {
                            Task {
                                await viewModel.removeItem(movieId: item.movie.id)
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                }
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.bottom, FlickerSpacing.xxxLarge)
        }
    }
    
    // MARK: - Loading Skeletons
    private var loadingSkeletons: some View {
        VStack(spacing: FlickerSpacing.medium) {
            ForEach(0..<4, id: \.self) { _ in
                HStack(spacing: FlickerSpacing.medium) {
                    FlickerSkeleton(.poster(width: 85, height: 125))
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        FlickerSkeleton(.text(width: 160, height: 16))
                        FlickerSkeleton(.text(width: 100, height: 12))
                        FlickerSkeleton(.text(width: 60, height: 12))
                        Spacer()
                        FlickerSkeleton(.text(width: 90, height: 10))
                    }
                    .padding(.vertical, FlickerSpacing.xSmall)
                    
                    Spacer()
                }
                .padding(FlickerSpacing.small)
                .background(FlickerColors.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            }
        }
    }
}
