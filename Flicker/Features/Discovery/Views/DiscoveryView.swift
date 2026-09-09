import SwiftUI

/// Central Discovery screen allowing cinematic browsing across Top Rated, New Releases,
/// Coming Soon, Trending, and multi-criteria advanced filters.
public struct DiscoveryView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: DiscoveryViewModel
    
    private let columns = [
        GridItem(.flexible(), spacing: FlickerSpacing.small),
        GridItem(.flexible(), spacing: FlickerSpacing.small),
        GridItem(.flexible(), spacing: FlickerSpacing.small)
    ]
    
    public init(initialCategory: DiscoveryCategory? = nil) {
        self._viewModel = State(initialValue: DiscoveryViewModel(initialCategory: initialCategory))
    }
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Header Bar
                headerBar
                
                // Quick Filter Pills (Category Tabs & Genres)
                DiscoveryQuickFilterBar(
                    selectedCategory: viewModel.filter.category,
                    selectedGenre: viewModel.filter.genre,
                    availableGenres: viewModel.availableGenres,
                    onSelectCategory: { category in
                        viewModel.selectCategory(category)
                    },
                    onSelectGenre: { genre in
                        viewModel.toggleGenre(genre)
                    }
                )
                .padding(.vertical, FlickerSpacing.small)
                
                // Content View
                ScrollView {
                    VStack(spacing: FlickerSpacing.medium) {
                        // Active Filter Indicator bar (if extra filters active)
                        if viewModel.filter.activeFilterCount > 0 {
                            activeFiltersNotice
                        }
                        
                        switch viewModel.state {
                        case .idle, .loading:
                            loadingGrid
                        case .loaded(let movies):
                            moviesGrid(movies)
                        case .empty:
                            emptyView
                        case .error(let message):
                            FlickerErrorView(message: message) {
                                Task {
                                    await viewModel.loadDiscovery()
                                }
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                    .padding(.bottom, 80)
                }
                .refreshable {
                    await viewModel.loadDiscovery()
                }
            }
        }
        .sheet(isPresented: $viewModel.isFilterSheetPresented) {
            DiscoveryFilterSheet(
                initialFilter: viewModel.filter,
                availableGenres: viewModel.availableGenres
            ) { appliedFilter in
                viewModel.applyFilter(appliedFilter)
            }
        }
        .task {
            await viewModel.loadDiscovery()
        }
    }
    
    // MARK: - Header Bar
    
    private var headerBar: some View {
        HStack {
            Text("Discover")
                .font(FlickerTypography.titleLarge)
                .foregroundColor(FlickerColors.textPrimary)
            
            Spacer()
            
            // Search button
            Button {
                router.navigate(to: .search)
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(FlickerColors.textSecondary)
                    .frame(width: 38, height: 38)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            
            // Advanced Filter button
            Button {
                viewModel.isFilterSheetPresented = true
            } label: {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(viewModel.filter.activeFilterCount > 0 ? FlickerColors.brandPrimary : FlickerColors.textSecondary)
                        .frame(width: 38, height: 38)
                        .background(
                            viewModel.filter.activeFilterCount > 0
                            ? FlickerColors.brandPrimary.opacity(0.15)
                            : FlickerColors.surfaceCard
                        )
                        .clipShape(Circle())
                    
                    if viewModel.filter.activeFilterCount > 0 {
                        Circle()
                            .fill(FlickerColors.brandPrimary)
                            .frame(width: 10, height: 10)
                            .offset(x: 2, y: -2)
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, FlickerSpacing.medium)
        .padding(.top, FlickerSpacing.small)
        .padding(.bottom, 4)
    }
    
    // MARK: - Active Filter Notice
    
    private var activeFiltersNotice: some View {
        HStack {
            HStack(spacing: 6) {
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .foregroundColor(FlickerColors.brandPrimary)
                    .font(.system(size: 13))
                Text("\(viewModel.filter.activeFilterCount) active filters")
                    .font(FlickerTypography.caption.weight(.bold))
                    .foregroundColor(FlickerColors.textPrimary)
            }
            
            Spacer()
            
            Button("Reset") {
                viewModel.resetFilters()
            }
            .font(FlickerTypography.caption.weight(.bold))
            .foregroundColor(FlickerColors.brandPrimary)
        }
        .padding(.horizontal, FlickerSpacing.small)
        .padding(.vertical, 8)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
    }
    
    // MARK: - Loading State
    
    private var loadingGrid: some View {
        LazyVGrid(columns: columns, spacing: FlickerSpacing.medium) {
            ForEach(0..<9, id: \.self) { _ in
                VStack(alignment: .leading, spacing: 6) {
                    RoundedRectangle(cornerRadius: FlickerRadius.medium)
                        .fill(FlickerColors.surfaceCard)
                        .aspectRatio(2/3, contentMode: .fit)
                        .overlay(
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                        )
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(FlickerColors.surfaceCard)
                        .frame(height: 12)
                    
                    RoundedRectangle(cornerRadius: 3)
                        .fill(FlickerColors.surfaceCard.opacity(0.6))
                        .frame(width: 50, height: 10)
                }
            }
        }
        .padding(.top, FlickerSpacing.small)
    }
    
    // MARK: - Loaded Movies Grid
    
    private func moviesGrid(_ movies: [Movie]) -> some View {
        LazyVGrid(columns: columns, spacing: FlickerSpacing.medium) {
            ForEach(movies) { movie in
                DiscoveryMovieCard(movie: movie) {
                    router.navigate(to: .movieDetail(id: movie.id))
                }
            }
        }
        .padding(.top, FlickerSpacing.xxSmall)
    }
    
    // MARK: - Empty State
    
    private var emptyView: some View {
        FlickerEmptyState(
            icon: "film.stack",
            title: "No Matching Titles",
            message: "No movies matched your filter criteria. Try picking another genre, country, or resetting filters.",
            actionTitle: "Reset All Filters",
            action: {
                viewModel.resetFilters()
            }
        )
        .padding(.top, 40)
    }
}
