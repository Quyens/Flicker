import SwiftUI

/// Header card displaying user identity, subscription status, and quick watchlist/history statistics (AGENTS.md Section 3).
public struct ProfileHeaderCard: View {
    let user: User
    let watchlistCount: Int
    let historyCount: Int
    let onWatchlistTap: () -> Void
    let onHistoryTap: () -> Void
    
    public init(
        user: User,
        watchlistCount: Int,
        historyCount: Int,
        onWatchlistTap: @escaping () -> Void,
        onHistoryTap: @escaping () -> Void
    ) {
        self.user = user
        self.watchlistCount = watchlistCount
        self.historyCount = historyCount
        self.onWatchlistTap = onWatchlistTap
        self.onHistoryTap = onHistoryTap
    }
    
    public var body: some View {
        VStack(spacing: FlickerSpacing.medium) {
            // User Identity Card
            VStack(spacing: FlickerSpacing.medium) {
                // Avatar
                ZStack {
                    if let avatarURL = user.avatarURL {
                        AsyncImage(url: avatarURL) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable().aspectRatio(contentMode: .fill)
                            default:
                                avatarPlaceholder(name: user.name)
                            }
                        }
                    } else {
                        avatarPlaceholder(name: user.name)
                    }
                }
                .frame(width: 90, height: 90)
                .clipShape(Circle())
                .overlay(
                    Circle().stroke(FlickerColors.brandPrimary, lineWidth: 2)
                )
                .shadow(color: FlickerColors.brandPrimary.opacity(0.3), radius: 12)
                
                // Name and Email
                VStack(spacing: FlickerSpacing.xxSmall) {
                    Text(user.name)
                        .font(FlickerTypography.titleMedium.weight(.bold))
                        .foregroundStyle(FlickerColors.textPrimary)
                    
                    Text(user.email)
                        .font(FlickerTypography.bodySmall)
                        .foregroundStyle(FlickerColors.textTertiary)
                }
                
                // Subscription Badge
                HStack(spacing: FlickerSpacing.xSmall) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 12))
                        .foregroundStyle(FlickerColors.warning)
                    
                    Text(user.subscriptionPlan.rawValue)
                        .font(FlickerTypography.caption.weight(.bold))
                        .foregroundStyle(FlickerColors.textPrimary)
                }
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.xxSmall)
                .background(FlickerColors.surfaceGlass)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
            }
            .frame(maxWidth: .infinity)
            .padding(FlickerSpacing.large)
            .background(FlickerColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.large))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.large)
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
            
            // Quick Stats Row
            HStack(spacing: FlickerSpacing.medium) {
                statCard(
                    title: "Watchlist",
                    count: "\(watchlistCount)",
                    icon: FlickerIcons.watchlist,
                    action: onWatchlistTap
                )
                
                statCard(
                    title: "History",
                    count: "\(historyCount)",
                    icon: "clock.arrow.circlepath",
                    action: onHistoryTap
                )
            }
        }
    }
    
    @ViewBuilder
    private func avatarPlaceholder(name: String) -> some View {
        ZStack {
            FlickerColors.surfaceCard
            Text(name.prefix(1).uppercased())
                .font(FlickerTypography.titleLarge)
                .foregroundStyle(FlickerColors.brandPrimary)
        }
    }
    
    @ViewBuilder
    private func statCard(title: String, count: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: FlickerSpacing.xSmall) {
                HStack(spacing: FlickerSpacing.xxSmall) {
                    Image(systemName: icon)
                        .font(.system(size: 13))
                        .foregroundStyle(FlickerColors.brandPrimary)
                    Text(title)
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textSecondary)
                }
                
                Text(count)
                    .font(FlickerTypography.titleLarge)
                    .foregroundStyle(FlickerColors.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .padding(FlickerSpacing.medium)
            .background(FlickerColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
