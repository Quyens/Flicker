import SwiftUI

/// Flicker Typography tokens and text modifiers supporting Dynamic Type.
public enum FlickerTypography {
    public static let displayHero = Font.system(size: 34, weight: .black, design: .rounded)
    public static let titleLarge = Font.system(size: 26, weight: .bold, design: .default)
    public static let titleMedium = Font.system(size: 20, weight: .semibold, design: .default)
    public static let titleSmall = Font.system(size: 16, weight: .semibold, design: .default)
    
    public static let bodyLarge = Font.system(size: 16, weight: .regular, design: .default)
    public static let bodyMedium = Font.system(size: 14, weight: .regular, design: .default)
    public static let bodySmall = Font.system(size: 12, weight: .regular, design: .default)
    
    public static let caption = Font.system(size: 11, weight: .medium, design: .default)
    public static let badge = Font.system(size: 10, weight: .bold, design: .rounded)
}
