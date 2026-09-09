import SwiftUI

/// Component displaying visual breakdown of offline movie storage vs available device storage.
public struct StorageUsageBarView: View {
    let storage: StorageBreakdown
    
    public init(storage: StorageBreakdown) {
        self.storage = storage
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Header stats
            HStack {
                HStack(spacing: 6) {
                    Circle()
                        .fill(FlickerColors.brandPrimary)
                        .frame(width: 8, height: 8)
                    Text("Flicker: \(storage.formattedFlickerUsage)")
                        .font(FlickerTypography.caption.weight(.bold))
                        .foregroundColor(FlickerColors.textPrimary)
                }
                
                Spacer()
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(FlickerColors.textTertiary)
                        .frame(width: 8, height: 8)
                    Text("Free Space: \(storage.formattedDeviceAvailable)")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textSecondary)
                }
            }
            
            // Storage Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Total device bar background
                    Capsule()
                        .fill(FlickerColors.surfaceGlass)
                        .frame(height: 7)
                    
                    // Flicker usage bar fill
                    let fillWidth = max(4, geo.size.width * CGFloat(min(1.0, storage.usageRatio * 8))) // scaled for visibility
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: min(geo.size.width, fillWidth), height: 7)
                }
            }
            .frame(height: 7)
        }
        .padding(FlickerSpacing.medium)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
}
