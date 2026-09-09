import SwiftUI

/// Screen presenting the user's complete viewing history with resume and clear actions (ROADMAP Phase 9).
public struct WatchHistoryView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: HistoryViewModel
    @State private var showClearConfirmation: Bool = false
    
    public init(viewModel: HistoryViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? HistoryViewModel())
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
                
                // Content
                ScrollView(showsIndicators: false) {
                    contentForState
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .confirmationDialog(
            "Clear Watch History?",
            isPresented: $showClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All History", role: .destructive) {
                Task { await viewModel.clearAllHistory() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will remove all saved playback progress across all titles.")
        }
        .task {
            await viewModel.loadHistory()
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
            
            Text("Watch History")
                .font(FlickerTypography.titleLarge)
                .foregroundStyle(FlickerColors.textPrimary)
            
            Spacer()
            
            if case .loaded(let items) = viewModel.state, !items.isEmpty {
                Button(action: { showClearConfirmation = true }) {
                    Text("Clear All")
                        .font(FlickerTypography.caption.weight(.medium))
                        .foregroundStyle(FlickerColors.textTertiary)
                }
            }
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
                icon: "clock.arrow.circlepath",
                title: "No Viewing History",
                message: "Movies and shows you watch will appear here so you can easily pick up where you left off.",
                actionTitle: "Browse Movies"
            ) {
                router.pop()
            }
            .padding(.top, FlickerSpacing.xxxLarge)
            
        case .error(let message):
            FlickerErrorView(
                title: "Unable to Load History",
                message: message
            ) {
                Task { await viewModel.loadHistory() }
            }
            .padding(.top, FlickerSpacing.xxxLarge)
            
        case .loaded(let items):
            LazyVStack(spacing: FlickerSpacing.medium) {
                ForEach(items) { item in
                    HistoryCardView(
                        item: item,
                        onResume: {
                            router.navigate(to: .player(id: item.movieId))
                        },
                        onRemove: {
                            Task {
                                await viewModel.removeItem(movieId: item.movieId)
                            }
                        }
                    )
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
                    FlickerSkeleton(.poster(width: 130, height: 75))
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        FlickerSkeleton(.text(width: 140, height: 14))
                        FlickerSkeleton(.text(width: 100, height: 12))
                        Spacer()
                        FlickerSkeleton(.text(width: 70, height: 10))
                    }
                    .padding(.vertical, FlickerSpacing.xxSmall)
                    
                    Spacer()
                }
                .padding(FlickerSpacing.small)
                .background(FlickerColors.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            }
        }
    }
}
