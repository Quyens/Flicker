import SwiftUI

/// Flicker standardized movie poster view with 2:3 aspect ratio, shimmer loading, and error fallbacks.
public struct FlickerPoster: View {
    private let imageURL: URL?
    private let title: String?
    private let cornerRadius: CGFloat
    private let showGradientOverlay: Bool
    
    public init(
        imageURL: URL? = nil,
        title: String? = nil,
        cornerRadius: CGFloat = FlickerRadius.medium,
        showGradientOverlay: Bool = false
    ) {
        self.imageURL = imageURL
        self.title = title
        self.cornerRadius = cornerRadius
        self.showGradientOverlay = showGradientOverlay
    }
    
    public var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                if let imageURL {
                    AsyncImage(url: imageURL) { phase in
                        switch phase {
                        case .empty:
                            FlickerSkeleton(.poster(
                                width: geometry.size.width,
                                height: geometry.size.height
                            ))
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        case .failure:
                            fallbackView
                        @unknown default:
                            fallbackView
                        }
                    }
                } else {
                    fallbackView
                }
                
                if showGradientOverlay {
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.clear,
                            Color.black.opacity(0.85)
                        ]),
                        startPoint: .center,
                        endPoint: .bottom
                    )
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
        }
        .aspectRatio(2.0 / 3.0, contentMode: .fit)
        .flickerShadow(FlickerShadows.card)
    }
    
    private var fallbackView: some View {
        ZStack {
            FlickerColors.surfaceCard
            VStack(spacing: FlickerSpacing.small) {
                Image(systemName: FlickerIcons.emptyList)
                    .font(.system(size: 28))
                    .foregroundStyle(FlickerColors.textTertiary)
                
                if let title {
                    Text(title)
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .padding(.horizontal, FlickerSpacing.small)
                }
            }
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HStack(spacing: FlickerSpacing.medium) {
            FlickerPoster(title: "Inception", showGradientOverlay: true)
                .frame(width: 140)
            FlickerPoster(title: "Interstellar")
                .frame(width: 140)
        }
        .padding()
    }
}
