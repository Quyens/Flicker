import SwiftUI

/// Flicker cinematic full-view or inline spinner loading component.
public struct FlickerLoadingView: View {
    private let message: String?
    @State private var isAnimating = false
    
    public init(message: String? = nil) {
        self.message = message
    }
    
    public var body: some View {
        VStack(spacing: FlickerSpacing.medium) {
            ZStack {
                // Background track
                Circle()
                    .stroke(FlickerColors.surfaceCard, lineWidth: 4)
                    .frame(width: 44, height: 44)
                
                // Animated gradient spinner
                Circle()
                    .trim(from: 0.0, to: 0.7)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                FlickerColors.brandPrimary.opacity(0.1),
                                FlickerColors.brandPrimary,
                                FlickerColors.brandGlow
                            ]),
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 4, lineCap: .round)
                    )
                    .frame(width: 44, height: 44)
                    .rotationEffect(.degrees(isAnimating ? 360 : 0))
                    .onAppear {
                        withAnimation(
                            .linear(duration: 1.0)
                            .repeatForever(autoreverses: false)
                        ) {
                            isAnimating = true
                        }
                    }
            }
            
            if let message {
                Text(message)
                    .font(FlickerTypography.bodySmall)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .flickerShadow(FlickerShadows.glow)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        FlickerLoadingView(message: "Discovering cinematic titles...")
    }
}
