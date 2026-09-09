import SwiftUI

/// Shimmer effect modifier simulating content loading across cards and text placeholders (AGENTS.md Section 17).
public struct FlickerShimmerModifier: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase: CGFloat = -1.0
    
    public func body(content: Content) -> some View {
        if reduceMotion {
            // Static subtle opacity when Reduce Motion is enabled in iOS Settings
            content
                .opacity(0.8)
                .accessibilityLabel("Loading content")
        } else {
            content
                .overlay(
                    GeometryReader { geometry in
                        let width = geometry.size.width
                        LinearGradient(
                            gradient: Gradient(stops: [
                                .init(color: Color.clear, location: 0.0),
                                .init(color: Color.white.opacity(0.12), location: 0.5),
                                .init(color: Color.clear, location: 1.0)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: width * 1.5)
                        .offset(x: phase * width * 1.5)
                    }
                )
                .mask(content)
                .onAppear {
                    withAnimation(
                        .linear(duration: 1.5)
                        .repeatForever(autoreverses: false)
                    ) {
                        phase = 1.0
                    }
                }
                .accessibilityLabel("Loading content")
        }
    }
}

public extension View {
    func flickerShimmer() -> some View {
        self.modifier(FlickerShimmerModifier())
    }
}

/// Pre-built skeleton primitives for loading states.
public struct FlickerSkeleton: View {
    public enum ShapeType {
        case text(width: CGFloat? = nil, height: CGFloat = 14)
        case poster(width: CGFloat = 130, height: CGFloat = 195)
        case backdrop(height: CGFloat = 220)
        case circle(size: CGFloat = 48)
    }
    
    private let shapeType: ShapeType
    
    public init(_ shapeType: ShapeType) {
        self.shapeType = shapeType
    }
    
    public var body: some View {
        switch shapeType {
        case .text(let width, let height):
            RoundedRectangle(cornerRadius: FlickerRadius.small)
                .fill(FlickerColors.surfaceCard)
                .frame(width: width, height: height)
                .flickerShimmer()
                
        case .poster(let width, let height):
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .fill(FlickerColors.surfaceCard)
                .frame(width: width, height: height)
                .flickerShimmer()
                
        case .backdrop(let height):
            RoundedRectangle(cornerRadius: FlickerRadius.large)
                .fill(FlickerColors.surfaceCard)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .flickerShimmer()
                
        case .circle(let size):
            Circle()
                .fill(FlickerColors.surfaceCard)
                .frame(width: size, height: size)
                .flickerShimmer()
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        VStack(spacing: FlickerSpacing.medium) {
            FlickerSkeleton(.backdrop(height: 180))
            HStack(spacing: FlickerSpacing.small) {
                FlickerSkeleton(.poster(width: 100, height: 150))
                FlickerSkeleton(.poster(width: 100, height: 150))
                FlickerSkeleton(.poster(width: 100, height: 150))
            }
            FlickerSkeleton(.text(width: 200, height: 16))
            FlickerSkeleton(.text(width: 140, height: 12))
        }
        .padding()
    }
}
