import SwiftUI

/// Flicker's cinematic dark design system colors.
public enum FlickerColors {
    // Backgrounds
    public static let backgroundPrimary = Color(red: 0.043, green: 0.047, blue: 0.063) // Deep Obsidian (#0B0C10)
    public static let backgroundSecondary = Color(red: 0.082, green: 0.090, blue: 0.118) // Slate Dark (#15171E)
    public static let backgroundTertiary = Color(red: 0.125, green: 0.137, blue: 0.176) // Elevated Surface (#20232D)
    
    // Cards & Surfaces
    public static let surfaceCard = Color(red: 0.098, green: 0.110, blue: 0.141) // Card background
    public static let surfaceGlass = Color.white.opacity(0.08) // Glassmorphism overlay
    
    // Brand & Accent
    public static let brandPrimary = Color(red: 0.902, green: 0.106, blue: 0.157) // Cinematic Crimson (#E61B28)
    public static let brandGlow = Color(red: 1.000, green: 0.250, blue: 0.300) // Glow accent
    public static let brandSecondary = Color(red: 0.950, green: 0.650, blue: 0.150) // Golden Amber for stars/ratings
    
    // Texts
    public static let textPrimary = Color(red: 0.96, green: 0.96, blue: 0.98) // Off-white
    public static let textSecondary = Color(red: 0.65, green: 0.68, blue: 0.74) // Muted slate
    public static let textTertiary = Color(red: 0.42, green: 0.45, blue: 0.52) // Subdued caption
    
    // Semantic States
    public static let success = Color(red: 0.18, green: 0.80, blue: 0.44)
    public static let warning = Color(red: 0.95, green: 0.65, blue: 0.15)
    public static let error = Color(red: 0.92, green: 0.25, blue: 0.25)
    
    // Borders & Dividers
    public static let borderSubtle = Color.white.opacity(0.10)
    public static let divider = Color.white.opacity(0.06)
}
