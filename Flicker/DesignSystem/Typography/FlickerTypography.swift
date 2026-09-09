import SwiftUI

/// Flicker Typography tokens and text modifiers supporting Dynamic Type (AGENTS.md Section 17 & ROADMAP Phase 19).
public enum FlickerTypography {
    public static let displayHero = Font.system(.largeTitle, design: .rounded).weight(.black)
    public static let titleLarge = Font.system(.title, design: .default).weight(.bold)
    public static let titleMedium = Font.system(.title2, design: .default).weight(.semibold)
    public static let titleSmall = Font.system(.headline, design: .default).weight(.semibold)
    
    public static let bodyLarge = Font.system(.body, design: .default)
    public static let bodyMedium = Font.system(.callout, design: .default)
    public static let bodySmall = Font.system(.subheadline, design: .default)
    
    public static let caption = Font.system(.caption, design: .default).weight(.medium)
    public static let badge = Font.system(.caption2, design: .rounded).weight(.bold)
}
