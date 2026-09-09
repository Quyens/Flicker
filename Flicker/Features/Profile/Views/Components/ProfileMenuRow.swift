import SwiftUI

/// Reusable menu action row with cinematic styling for profile and settings screens (AGENTS.md Section 3 & 10).
public struct ProfileMenuRow: View {
    let title: String
    let icon: String
    let badge: String?
    let action: () -> Void
    
    public init(
        title: String,
        icon: String,
        badge: String? = nil,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.badge = badge
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: FlickerSpacing.medium) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(FlickerColors.brandPrimary)
                    .frame(width: 24)
                
                Text(title)
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textPrimary)
                
                Spacer()
                
                if let badge {
                    Text(badge)
                        .font(FlickerTypography.caption.weight(.semibold))
                        .foregroundStyle(FlickerColors.textTertiary)
                }
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(FlickerColors.textTertiary)
            }
            .padding(FlickerSpacing.medium)
        }
        .buttonStyle(.plain)
    }
}
