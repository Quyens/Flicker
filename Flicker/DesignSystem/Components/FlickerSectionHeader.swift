import SwiftUI

/// Flicker standardized section header for carousels and lists.
public struct FlickerSectionHeader: View {
    private let title: String
    private let badgeText: String?
    private let seeAllAction: (() -> Void)?
    
    public init(
        title: String,
        badgeText: String? = nil,
        seeAllAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.badgeText = badgeText
        self.seeAllAction = seeAllAction
    }
    
    public var body: some View {
        HStack(alignment: .center, spacing: FlickerSpacing.small) {
            // Title
            Text(title)
                .font(FlickerTypography.titleMedium)
                .foregroundStyle(FlickerColors.textPrimary)
            
            // Optional Badge
            if let badgeText {
                FlickerBadge(.custom(text: badgeText, icon: FlickerIcons.fire, color: FlickerColors.brandPrimary))
            }
            
            Spacer()
            
            // Optional "See All" action
            if let seeAllAction {
                Button(action: seeAllAction) {
                    HStack(spacing: FlickerSpacing.xxSmall) {
                        Text("See All")
                            .font(FlickerTypography.bodySmall.weight(.medium))
                        Image(systemName: FlickerIcons.chevronRight)
                            .font(.system(size: 11, weight: .bold))
                    }
                    .foregroundStyle(FlickerColors.brandGlow)
                }
                .accessibilityLabel("See all \(title)")
            }
        }
        .padding(.horizontal, FlickerSpacing.large)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        VStack(spacing: FlickerSpacing.large) {
            FlickerSectionHeader(title: "Trending Now", badgeText: "Hot") {}
            FlickerSectionHeader(title: "Top Rated Movies")
        }
    }
}
