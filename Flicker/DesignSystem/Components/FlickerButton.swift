import SwiftUI

/// Flicker standardized button with multiple visual styles, animations, and loading states.
public struct FlickerButton: View {
    public enum Style {
        case primary
        case secondary
        case ghost
        case iconOnly
    }
    
    public enum Size {
        case small
        case medium
        case large
        
        var verticalPadding: CGFloat {
            switch self {
            case .small: return FlickerSpacing.xSmall
            case .medium: return FlickerSpacing.small
            case .large: return FlickerSpacing.medium
            }
        }
        
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return FlickerSpacing.small
            case .medium: return FlickerSpacing.medium
            case .large: return FlickerSpacing.large
            }
        }
        
        var font: Font {
            switch self {
            case .small: return FlickerTypography.bodySmall.weight(.semibold)
            case .medium: return FlickerTypography.titleSmall
            case .large: return FlickerTypography.titleMedium
            }
        }
    }
    
    private let title: String?
    private let icon: String?
    private let style: Style
    private let size: Size
    private let isLoading: Bool
    private let action: () -> Void
    
    public init(
        title: String? = nil,
        icon: String? = nil,
        style: Style = .primary,
        size: Size = .medium,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.size = size
        self.isLoading = isLoading
        self.action = action
    }
    
    public var body: some View {
        Button(action: {
            guard !isLoading else { return }
            action()
        }) {
            HStack(spacing: FlickerSpacing.small) {
                if isLoading {
                    ProgressView()
                        .tint(foregroundColor)
                        .scaleEffect(0.9)
                } else {
                    if let icon {
                        Image(systemName: icon)
                            .font(size.font)
                    }
                    if let title {
                        Text(title)
                            .font(size.font)
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                }
            }
            .foregroundStyle(foregroundColor)
            .padding(.vertical, size.verticalPadding)
            .padding(.horizontal, style == .iconOnly ? size.verticalPadding : size.horizontalPadding)
            .frame(minWidth: style == .iconOnly ? 44 : nil, minHeight: 44)
            .background(backgroundView)
            .clipShape(buttonShape)
            .overlay(borderOverlay)
            .contentShape(buttonShape)
        }
        .buttonStyle(FlickerPressableButtonStyle(style: style))
        .disabled(isLoading)
        .accessibilityLabel(title ?? (icon != nil ? "Button" : ""))
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary:
            return FlickerColors.textPrimary
        case .secondary:
            return FlickerColors.textPrimary
        case .ghost:
            return FlickerColors.brandGlow
        case .iconOnly:
            return FlickerColors.textPrimary
        }
    }
    
    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .primary:
            FlickerColors.brandPrimary
        case .secondary:
            FlickerColors.surfaceGlass
        case .ghost:
            Color.clear
        case .iconOnly:
            FlickerColors.surfaceCard
        }
    }
    
    private var buttonShape: some Shape {
        RoundedRectangle(
            cornerRadius: style == .iconOnly ? FlickerRadius.full : FlickerRadius.medium
        )
    }
    
    @ViewBuilder
    private var borderOverlay: some View {
        switch style {
        case .secondary, .iconOnly:
            RoundedRectangle(
                cornerRadius: style == .iconOnly ? FlickerRadius.full : FlickerRadius.medium
            )
            .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        case .primary, .ghost:
            EmptyView()
        }
    }
}

/// Custom button style giving tactile micro-interactions
public struct FlickerPressableButtonStyle: ButtonStyle {
    let style: FlickerButton.Style
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.65), value: configuration.isPressed)
            .flickerShadow(style == .primary ? FlickerShadows.glow : FlickerShadows.card)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        
        VStack(spacing: FlickerSpacing.medium) {
            FlickerButton(title: "Play Now", icon: FlickerIcons.play, style: .primary) {}
            FlickerButton(title: "Watch Trailer", icon: FlickerIcons.info, style: .secondary) {}
            FlickerButton(title: "More Info", style: .ghost) {}
            FlickerButton(icon: FlickerIcons.watchlistAdd, style: .iconOnly) {}
            FlickerButton(title: "Loading...", style: .primary, isLoading: true) {}
        }
        .padding()
    }
}
