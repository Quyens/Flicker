import SwiftUI

/// Main cinematic search discovery screen for Flicker (ROADMAP Phase 7).
public struct SearchView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: SearchViewModel
    
    public init(viewModel: SearchViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? SearchViewModel())
    }
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Search Header with Back Button
                HStack(spacing: FlickerSpacing.small) {
                    Button(action: { router.pop() }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(FlickerColors.textPrimary)
                            .frame(width: 40, height: 40)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Back")
                    
                    SearchBarView(
                        query: $viewModel.query,
                        isFilterActive: viewModel.filter.isActive,
                        onFilterTap: {
                            viewModel.isFilterSheetPresented = true
                        },
                        onClearTap: {
                            viewModel.query = ""
                        }
                    )
                }
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.top, FlickerSpacing.small)
                .padding(.bottom, FlickerSpacing.medium)
                
                // Active Filters Chip Banner (if active)
                if viewModel.filter.isActive {
                    activeFiltersBanner
                        .padding(.bottom, FlickerSpacing.small)
                }
                
                // Dynamic Search Content
                ScrollView(showsIndicators: false) {
                    contentForState
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $viewModel.isFilterSheetPresented) {
            SearchFilterSheet(
                filter: $viewModel.filter,
                onApply: { updatedFilter in
                    viewModel.applyFilter(updatedFilter)
                },
                onDismiss: {
                    viewModel.isFilterSheetPresented = false
                }
            )
        }
        .task {
            await viewModel.loadRecentSearches()
        }
    }
    
    // MARK: - Content States
    @ViewBuilder
    private var contentForState: some View {
        switch viewModel.state {
        case .idle:
            RecentSearchesView(
                recentSearches: viewModel.recentSearches,
                onSelect: { term in
                    viewModel.selectRecentSearch(term)
                },
                onRemove: { term in
                    Task { await viewModel.removeRecentSearch(term) }
                },
                onClearAll: {
                    Task { await viewModel.clearAllRecentSearches() }
                }
            )
            .padding(.top, FlickerSpacing.medium)
            
        case .searching:
            searchSkeletonGrid
                .padding(.top, FlickerSpacing.medium)
            
        case .empty(let query):
            FlickerEmptyState(
                icon: "magnifyingglass",
                title: "No Movies Found",
                message: "We couldn't find any movies matching \"\(query)\". Try adjusting your keywords or clearing filters.",
                actionTitle: viewModel.filter.isActive ? "Reset Filters" : "Clear Search"
            ) {
                if viewModel.filter.isActive {
                    viewModel.resetFilter()
                } else {
                    viewModel.query = ""
                }
            }
            .padding(.top, FlickerSpacing.xxLarge)
            
        case .error(let message):
            FlickerErrorView(
                title: "Search Unavailable",
                message: message
            ) {
                Task { await viewModel.retry() }
            }
            .padding(.top, FlickerSpacing.xxLarge)
            
        case .loaded(let movies):
            SearchResultsGridView(movies: movies) { selectedMovie in
                router.navigate(to: .movieDetail(id: selectedMovie.id))
            }
            .padding(.top, FlickerSpacing.medium)
        }
    }
    
    // MARK: - Active Filter Banner
    private var activeFiltersBanner: some View {
        HStack(spacing: FlickerSpacing.small) {
            Image(systemName: "line.3.horizontal.decrease.circle.fill")
                .font(.system(size: 13))
                .foregroundStyle(FlickerColors.brandPrimary)
            
            Text("Filters Active")
                .font(FlickerTypography.caption.weight(.semibold))
                .foregroundStyle(FlickerColors.textPrimary)
            
            Spacer()
            
            Button(action: {
                viewModel.resetFilter()
            }) {
                Text("Clear All")
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.brandPrimary)
            }
        }
        .padding(.horizontal, FlickerSpacing.large)
        .padding(.vertical, FlickerSpacing.xSmall)
        .background(FlickerColors.brandPrimary.opacity(0.12))
    }
    
    // MARK: - Skeleton Loading Grid
    private var searchSkeletonGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: FlickerSpacing.medium),
            GridItem(.flexible(), spacing: FlickerSpacing.medium)
        ]
        
        return LazyVGrid(columns: columns, spacing: FlickerSpacing.large) {
            ForEach(0..<6, id: \.self) { _ in
                VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                    FlickerSkeleton(.poster(width: 155, height: 230))
                        .frame(maxWidth: .infinity)
                    
                    FlickerSkeleton(.text(width: 120, height: 14))
                    
                    FlickerSkeleton(.text(width: 80, height: 10))
                }
            }
        }
        .padding(.horizontal, FlickerSpacing.large)
    }
}
