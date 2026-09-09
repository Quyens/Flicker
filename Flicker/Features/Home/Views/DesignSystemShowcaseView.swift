import SwiftUI

/// Interactive catalog and verification view for Flicker's Design System (Phase 1).
public struct DesignSystemShowcaseView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var isButtonLoading = false
    @State private var isShowingLoadingOverlay = false
    @State private var selectedDemoState: DemoState = .components
    
    enum DemoState: String, CaseIterable {
        case components = "Components"
        case loading = "Skeleton"
        case empty = "Empty State"
        case error = "Error View"
    }
    
    public init() {}
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Custom Top Bar
                HStack {
                    Button(action: { router.pop() }) {
                        Image(systemName: FlickerIcons.chevronLeft)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(FlickerColors.textPrimary)
                            .frame(width: 44, height: 44)
                            .background(FlickerColors.surfaceGlass)
                            .clipShape(Circle())
                    }
                    
                    Text("Design System Showcase")
                        .font(FlickerTypography.titleMedium)
                        .foregroundStyle(FlickerColors.textPrimary)
                    
                    Spacer()
                }
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.vertical, FlickerSpacing.small)
                
                // Segmented Picker
                Picker("Showcase Mode", selection: $selectedDemoState) {
                    ForEach(DemoState.allCases, id: \.self) { state in
                        Text(state.rawValue).tag(state)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.bottom, FlickerSpacing.medium)
                
                // Content View according to segment
                ScrollView {
                    VStack(alignment: .leading, spacing: FlickerSpacing.xxLarge) {
                        switch selectedDemoState {
                        case .components:
                            componentsShowcase
                        case .loading:
                            skeletonShowcase
                        case .empty:
                            emptyShowcase
                        case .error:
                            errorShowcase
                        }
                    }
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
            }
            
            if isShowingLoadingOverlay {
                ZStack {
                    Color.black.opacity(0.75).ignoresSafeArea()
                    VStack(spacing: FlickerSpacing.large) {
                        FlickerLoadingView(message: "Connecting to movie service...")
                        FlickerButton(title: "Dismiss", style: .ghost) {
                            isShowingLoadingOverlay = false
                        }
                    }
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
    
    // MARK: - Components Showcase
    private var componentsShowcase: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.xxLarge) {
            // 1. Color Palette Tokens
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "1. Brand & Surface Colors")
                
                HStack(spacing: FlickerSpacing.small) {
                    colorChip(name: "Crimson", color: FlickerColors.brandPrimary)
                    colorChip(name: "Glow", color: FlickerColors.brandGlow)
                    colorChip(name: "Obsidian", color: FlickerColors.backgroundPrimary)
                    colorChip(name: "Card", color: FlickerColors.surfaceCard)
                    colorChip(name: "Amber", color: FlickerColors.brandSecondary)
                }
                .padding(.horizontal, FlickerSpacing.large)
            }
            
            // 2. Buttons
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "2. Buttons & Interactions")
                
                VStack(spacing: FlickerSpacing.small) {
                    HStack(spacing: FlickerSpacing.small) {
                        FlickerButton(title: "Play Now", icon: FlickerIcons.play, style: .primary) {}
                        FlickerButton(title: "Trailer", icon: FlickerIcons.info, style: .secondary) {}
                    }
                    
                    HStack(spacing: FlickerSpacing.small) {
                        FlickerButton(title: isButtonLoading ? "Loading..." : "Test Spinner", style: .primary, isLoading: isButtonLoading) {
                            isButtonLoading = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                isButtonLoading = false
                            }
                        }
                        
                        FlickerButton(title: "Show Overlay Loader", style: .ghost) {
                            isShowingLoadingOverlay = true
                        }
                        
                        FlickerButton(icon: FlickerIcons.watchlistAdd, style: .iconOnly) {}
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
            }
            
            // 3. Badges
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "3. Badges & Indicators")
                
                HStack(spacing: FlickerSpacing.small) {
                    FlickerBadge(.rating(score: 8.8))
                    FlickerBadge(.quality(label: "4K UHD"))
                    FlickerBadge(.quality(label: "HDR 10+"))
                    FlickerBadge(.genre(name: "Sci-Fi"))
                    FlickerBadge(.genre(name: "Action"))
                }
                .padding(.horizontal, FlickerSpacing.large)
            }
            
            // 4. Movie Cards & Posters
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "4. Movie Cards (Pressable)", badgeText: "Interactive")
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: FlickerSpacing.medium) {
                        FlickerMovieCard(
                            title: "Dune: Part Two",
                            rating: 8.8,
                            releaseYear: "2024",
                            genre: "Sci-Fi",
                            width: 140
                        ) {}
                        
                        FlickerMovieCard(
                            title: "Interstellar",
                            rating: 8.7,
                            releaseYear: "2014",
                            genre: "Adventure",
                            width: 140
                        ) {}
                        
                        FlickerMovieCard(
                            title: "Blade Runner 2049",
                            rating: 8.0,
                            releaseYear: "2017",
                            genre: "Cyberpunk",
                            width: 140
                        ) {}
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
        }
    }
    
    // MARK: - Skeleton Showcase
    private var skeletonShowcase: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.large) {
            FlickerSectionHeader(title: "Shimmer Skeleton Placeholders")
            
            VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                Text("Backdrop Hero Skeleton")
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textTertiary)
                    .padding(.horizontal, FlickerSpacing.large)
                
                FlickerSkeleton(.backdrop(height: 180))
                    .padding(.horizontal, FlickerSpacing.large)
                
                Text("Poster Row Skeleton")
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textTertiary)
                    .padding(.horizontal, FlickerSpacing.large)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: FlickerSpacing.medium) {
                        ForEach(0..<4) { _ in
                            VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                                FlickerSkeleton(.poster(width: 120, height: 180))
                                FlickerSkeleton(.text(width: 100, height: 14))
                                FlickerSkeleton(.text(width: 60, height: 10))
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
        }
    }
    
    // MARK: - Empty State Showcase
    private var emptyShowcase: some View {
        VStack(spacing: FlickerSpacing.medium) {
            FlickerEmptyState(
                icon: FlickerIcons.watchlist,
                title: "Your Watchlist is Empty",
                message: "You haven't saved any movies or TV shows yet. Explore trending titles to add them to your personal queue.",
                actionTitle: "Explore Trending Movies"
            ) {
                selectedDemoState = .components
            }
        }
        .frame(minHeight: 400)
    }
    
    // MARK: - Error State Showcase
    private var errorShowcase: some View {
        VStack(spacing: FlickerSpacing.medium) {
            FlickerErrorView(
                title: "Connection Failed",
                message: "We were unable to load movie data due to a network interruption. Please verify your connection."
            ) {
                selectedDemoState = .components
            }
        }
        .frame(minHeight: 400)
    }
    
    @ViewBuilder
    private func colorChip(name: String, color: Color) -> some View {
        VStack(spacing: FlickerSpacing.xxSmall) {
            RoundedRectangle(cornerRadius: FlickerRadius.small)
                .fill(color)
                .frame(width: 50, height: 40)
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.small)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
            Text(name)
                .font(FlickerTypography.badge)
                .foregroundStyle(FlickerColors.textSecondary)
        }
    }
}

#Preview {
    DesignSystemShowcaseView()
        .environment(NavigationRouter())
}
