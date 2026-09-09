import SwiftUI

/// Flicker standardized badge component for ratings, tags, and quality indicators.
public struct FlickerBadge: View {
    public enum Variant {
        case rating(score: Double)
        case quality(label: String)
        case genre(name: String)
        case custom(text: String, icon: String?, color: Color)
    }
    
    private let variant: Variant
    
    public init(_ variant: Variant) {
        self.variant = variant
    }
    
    public var body: some View {
        HStack(spacing: FlickerSpacing.xxSmall) {
            switch variant {
            case .rating(let score):
                Image(systemName: FlickerIcons.star)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(FlickerColors.brandSecondary)
                Text(String(format: "%.1f", score))
                    .font(FlickerTypography.badge)
                    .foregroundStyle(FlickerColors.textPrimary)
                    
            case .quality(let label):
                Text(label.uppercased())
                    .font(FlickerTypography.badge)
                    .foregroundStyle(FlickerColors.textSecondary)
                    
            case .genre(let name):
                Text(name)
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
                    
            case .custom(let text, let icon, let color):
                if let icon {
                    Image(systemName: icon)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(color)
                }
                Text(text)
                    .font(FlickerTypography.badge)
                    .foregroundStyle(color)
            }
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .background(badgeBackground)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: 1)
        )
    }
    
    private var horizontalPadding: CGFloat {
        switch variant {
        case .genre: return FlickerSpacing.small
        default: return FlickerSpacing.xSmall
        }
    }
    
    private var verticalPadding: CGFloat {
        switch variant {
        case .genre: return FlickerSpacing.xxSmall
        default: return FlickerSpacing.xxxSmall
        }
    }
    
    private var cornerRadius: CGFloat {
        switch variant {
        case .genre: return FlickerRadius.full
        default: return FlickerRadius.small
        }
    }
    
    private var badgeBackground: Color {
        switch variant {
        case .rating:
            return FlickerColors.surfaceCard
        case .quality:
            return FlickerColors.surfaceGlass
        case .genre:
            return FlickerColors.backgroundTertiary
        case .custom:
            return FlickerColors.surfaceCard
        }
    }
    
    private var borderColor: Color {
        switch variant {
        case .quality:
            return FlickerColors.borderSubtle
        default:
            return Color.clear
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HStack(spacing: FlickerSpacing.small) {
            FlickerBadge(.rating(score: 8.9))
            FlickerBadge(.quality(label: "4K UHD"))
            FlickerBadge(.quality(label: "HDR"))
            FlickerBadge(.genre(name: "Sci-Fi"))
        }
        .padding()
    }
}
