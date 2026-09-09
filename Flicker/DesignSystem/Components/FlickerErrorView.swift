import SwiftUI

/// Flicker standardized error state view with retry action (AGENTS.md Section 16).
public struct FlickerErrorView: View {
    private let title: String
    private let message: String
    private let retryAction: () -> Void
    
    public init(
        title: String = "Unable to Load Content",
        message: String = "Something went wrong while connecting to our movie servers. Please check your internet connection and try again.",
        retryAction: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.retryAction = retryAction
    }
    
    public var body: some View {
        VStack(spacing: FlickerSpacing.large) {
            // Error icon
            ZStack {
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(FlickerColors.error.opacity(0.3), lineWidth: 1)
                    )
                
                Image(systemName: FlickerIcons.alert)
                    .font(.system(size: 36, weight: .regular))
                    .foregroundStyle(FlickerColors.error)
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
                    .lineLimit(4)
            }
            .padding(.horizontal, FlickerSpacing.xxLarge)
            
            // Retry button
            FlickerButton(
                title: "Try Again",
                icon: FlickerIcons.refresh,
                style: .primary,
                size: .medium,
                action: retryAction
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(FlickerSpacing.large)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        FlickerErrorView {}
    }
}
