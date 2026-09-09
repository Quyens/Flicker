import SwiftUI

/// Single notification row displaying icon badge, title, preview text, time ago, and unread indicator.
public struct NotificationRowView: View {
    let notification: FlickerNotification
    let onTap: () -> Void
    let onDelete: () -> Void
    
    public init(
        notification: FlickerNotification,
        onTap: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.notification = notification
        self.onTap = onTap
        self.onDelete = onDelete
    }
    
    public var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: FlickerSpacing.medium) {
                // Type Icon in rounded square
                typeIconView
                
                // Content (Title, message, time ago)
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(notification.title)
                            .font(FlickerTypography.bodyMedium.weight(notification.isRead ? .semibold : .bold))
                            .foregroundColor(notification.isRead ? FlickerColors.textPrimary : .white)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Text(notification.timeAgoDisplay)
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textTertiary)
                    }
                    
                    Text(notification.message)
                        .font(FlickerTypography.bodySmall)
                        .foregroundColor(FlickerColors.textSecondary)
                        .lineLimit(2)
                        .lineSpacing(2)
                }
                
                // Unread dot indicator
                if !notification.isRead {
                    Circle()
                        .fill(FlickerColors.brandPrimary)
                        .frame(width: 8, height: 8)
                        .padding(.top, 6)
                }
            }
            .padding(FlickerSpacing.medium)
            .background(
                notification.isRead
                ? FlickerColors.surfaceCard
                : FlickerColors.surfaceCard.opacity(0.8)
            )
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(
                        notification.isRead ? FlickerColors.borderSubtle : FlickerColors.brandPrimary.opacity(0.3),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    private var typeIconView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: FlickerRadius.small)
                .fill(iconBackgroundColor)
                .frame(width: 44, height: 44)
            
            Image(systemName: notification.type.iconName)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(iconForegroundColor)
        }
    }
    
    private var iconBackgroundColor: Color {
        switch notification.type {
        case .newMovie:
            return FlickerColors.brandPrimary.opacity(0.18)
        case .newEpisode:
            return Color.purple.opacity(0.18)
        case .watchlistRelease:
            return FlickerColors.brandSecondary.opacity(0.18)
        case .continueWatchingReminder:
            return Color.blue.opacity(0.18)
        case .system:
            return FlickerColors.surfaceGlass
        }
    }
    
    private var iconForegroundColor: Color {
        switch notification.type {
        case .newMovie:
            return FlickerColors.brandPrimary
        case .newEpisode:
            return Color.purple
        case .watchlistRelease:
            return FlickerColors.brandSecondary
        case .continueWatchingReminder:
            return Color.cyan
        case .system:
            return FlickerColors.textSecondary
        }
    }
}
