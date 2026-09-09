import SwiftUI

/// Screen presenting privacy-first on-device usage insights and event activity logs (ROADMAP Phase 17).
public struct UsageInsightsView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel = AnalyticsInsightsViewModel()
    @State private var showingClearConfirmation: Bool = false
    
    public init() {}
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            switch viewModel.state {
            case .loading:
                FlickerLoadingView(message: "Loading usage insights...")
                
            case .error(let message):
                FlickerErrorView(
                    title: "Failed to Load Insights",
                    message: message,
                    retryAction: {
                        Task { await viewModel.loadData() }
                    }
                )
                
            case .loaded(let insights, let events):
                loadedContent(insights: insights, events: events)
            }
        }
        .navigationTitle("Usage Insights")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: { showingClearConfirmation = true }) {
                    Image(systemName: "trash")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(FlickerColors.brandPrimary)
                }
                .accessibilityLabel("Clear Analytics Data")
            }
        }
        .confirmationDialog(
            "Clear Analytics History?",
            isPresented: $showingClearConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All History", role: .destructive) {
                Task { await viewModel.clearAllData() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("All logged on-device events and aggregated metrics will be permanently erased.")
        }
        .task {
            await viewModel.loadData()
        }
    }
    
    @ViewBuilder
    private func loadedContent(insights: AnalyticsInsights, events: [AnalyticsEvent]) -> some View {
        ScrollView {
            VStack(spacing: FlickerSpacing.xLarge) {
                // 1. Privacy Banner
                privacyBanner
                
                // 2. Metrics Grid
                metricsGrid(insights: insights)
                
                // 3. Activity Timeline
                VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                    FlickerSectionHeader(
                        title: "Recent Activity",
                        badgeText: "\(events.count)"
                    )
                    
                    if events.isEmpty {
                        VStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 36))
                                .foregroundStyle(FlickerColors.textTertiary)
                            Text("No recent activities recorded yet.")
                                .font(FlickerTypography.bodyMedium)
                                .foregroundStyle(FlickerColors.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, FlickerSpacing.xxxLarge)
                    } else {
                        LazyVStack(spacing: FlickerSpacing.small) {
                            ForEach(events) { event in
                                eventRow(event: event)
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                    }
                }
            }
            .padding(.vertical, FlickerSpacing.large)
        }
    }
    
    // MARK: - Privacy Banner
    private var privacyBanner: some View {
        HStack(spacing: FlickerSpacing.medium) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 28))
                .foregroundStyle(FlickerColors.brandPrimary)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("100% On-Device & Private")
                    .font(FlickerTypography.titleSmall)
                    .foregroundStyle(FlickerColors.textPrimary)
                
                Text("Flicker logs non-sensitive product events strictly on your device to personalize your experience. No personal data is tracked or shared.")
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
                    .lineLimit(3)
            }
        }
        .padding(FlickerSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FlickerColors.surfaceCard)
        .cornerRadius(FlickerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        .padding(.horizontal, FlickerSpacing.large)
    }
    
    // MARK: - Metrics Grid
    private func metricsGrid(insights: AnalyticsInsights) -> some View {
        VStack(spacing: FlickerSpacing.small) {
            HStack(spacing: FlickerSpacing.small) {
                metricCard(
                    title: "Movies Opened",
                    value: "\(insights.totalMoviesOpened)",
                    icon: "film.stack",
                    color: FlickerColors.brandPrimary
                )
                
                metricCard(
                    title: "Movies Played",
                    value: "\(insights.totalMoviesPlayed)",
                    icon: "play.circle.fill",
                    color: Color.green
                )
            }
            
            HStack(spacing: FlickerSpacing.small) {
                metricCard(
                    title: "Searches",
                    value: "\(insights.totalSearches)",
                    icon: "magnifyingglass",
                    color: Color.blue
                )
                
                metricCard(
                    title: "Downloads",
                    value: "\(insights.totalDownloads)",
                    icon: "arrow.down.circle.fill",
                    color: Color.orange
                )
            }
        }
        .padding(.horizontal, FlickerSpacing.large)
    }
    
    private func metricCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
            }
            
            Text(value)
                .font(FlickerTypography.titleLarge.weight(.bold))
                .foregroundStyle(FlickerColors.textPrimary)
            
            Text(title)
                .font(FlickerTypography.caption)
                .foregroundStyle(FlickerColors.textSecondary)
        }
        .padding(FlickerSpacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FlickerColors.surfaceCard)
        .cornerRadius(FlickerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
    
    // MARK: - Event Row
    private func eventRow(event: AnalyticsEvent) -> some View {
        HStack(spacing: FlickerSpacing.medium) {
            // Event Icon
            ZStack {
                Circle()
                    .fill(eventColor(for: event.type).opacity(0.15))
                    .frame(width: 38, height: 38)
                
                Image(systemName: eventIcon(for: event.type))
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(eventColor(for: event.type))
            }
            
            // Event Info
            VStack(alignment: .leading, spacing: 2) {
                Text(event.title)
                    .font(FlickerTypography.bodyMedium.weight(.semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                
                Text(event.subtitle)
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
            
            Spacer()
            
            // Relative Timestamp
            Text(event.timestamp, style: .time)
                .font(FlickerTypography.caption)
                .foregroundStyle(FlickerColors.textTertiary)
        }
        .padding(FlickerSpacing.small)
        .background(FlickerColors.surfaceCard.opacity(0.7))
        .cornerRadius(FlickerRadius.small)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.small)
                .stroke(FlickerColors.borderSubtle, lineWidth: 0.5)
        )
    }
    
    private func eventIcon(for type: AnalyticsEventType) -> String {
        switch type {
        case .appLaunch: return "power"
        case .movieOpened: return "eye.fill"
        case .moviePlayed: return "play.fill"
        case .playbackCompleted: return "checkmark.circle.fill"
        case .search: return "magnifyingglass"
        case .watchlistAction: return "bookmark.fill"
        case .downloadAction: return "arrow.down.to.line"
        case .subscriptionConversion: return "crown.fill"
        }
    }
    
    private func eventColor(for type: AnalyticsEventType) -> Color {
        switch type {
        case .appLaunch: return FlickerColors.textSecondary
        case .movieOpened: return Color.cyan
        case .moviePlayed: return Color.green
        case .playbackCompleted: return Color.mint
        case .search: return Color.blue
        case .watchlistAction: return FlickerColors.brandPrimary
        case .downloadAction: return Color.orange
        case .subscriptionConversion: return Color.yellow
        }
    }
}
