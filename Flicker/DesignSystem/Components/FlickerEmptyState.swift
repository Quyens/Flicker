import SwiftUI

/// Flicker standardized empty state view for empty lists, search with no results, or empty watchlist.
public struct FlickerEmptyState: View {
    private let icon: String
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: (() -> Void)?
    
    public init(
        icon: String = FlickerIcons.emptyList,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.icon = icon
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }
    
    public var body: some View {
        VStack(spacing: FlickerSpacing.large) {
            // Icon in glowing circular container
            ZStack {
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(FlickerColors.brandPrimary)
            }
            .flickerShadow(FlickerShadows.card)
            
            // Text content
            VStack(spacing: FlickerSpacing.xSmall) {
                Text(title)
                    .font(FlickerTypography.titleMedium)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .multilineTextAlignment(.center)
                
                Text(message)
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
            }
            .padding(.horizontal, FlickerSpacing.xxLarge)
            
            // Action button
            if let actionTitle, let action {
                FlickerButton(
                    title: actionTitle,
                    style: .secondary,
                    size: .medium,
                    action: action
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(FlickerSpacing.large)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        FlickerEmptyState(
            icon: FlickerIcons.watchlist,
            title: "Your Watchlist is Empty",
            message: "Explore thousands of movies and TV shows and tap the bookmark icon to save them for later.",
            actionTitle: "Explore Movies"
        ) {}
    }
}
