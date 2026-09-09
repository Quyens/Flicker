import SwiftUI

/// Flicker standardized shadows and elevation tokens.
public enum FlickerShadows {
    /// Subtle shadow for surface cards
    public static let card = ShadowConfig(
        color: Color.black.opacity(0.35),
        radius: 8,
        x: 0,
        y: 4
    )
    
    /// Radiant crimson glow for featured action buttons (Watch/Play)
    public static let glow = ShadowConfig(
        color: FlickerColors.brandPrimary.opacity(0.45),
        radius: 12,
        x: 0,
        y: 4
    )
    
    /// Deep elevation shadow for modals, sheets and floating overlays
    public static let modal = ShadowConfig(
        color: Color.black.opacity(0.60),
        radius: 20,
        x: 0,
        y: 10
    )
    
    public struct ShadowConfig: Sendable {
        public let color: Color
        public let radius: CGFloat
        public let x: CGFloat
        public let y: CGFloat
        
        public init(color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
            self.color = color
            self.radius = radius
            self.x = x
            self.y = y
        }
    }
}

public extension View {
    /// Applies a Flicker standard shadow configuration.
    func flickerShadow(_ config: FlickerShadows.ShadowConfig) -> some View {
        self.shadow(color: config.color, radius: config.radius, x: config.x, y: config.y)
    }
}
