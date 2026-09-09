import SwiftUI

/// Section displaying official trailer preview card with play trigger.
public struct TrailerSection: View {
    private let backdropURL: URL?
    private let title: String
    private let onPlayTrailer: () -> Void
    
    public init(
        backdropURL: URL?,
        title: String,
        onPlayTrailer: @escaping () -> Void
    ) {
        self.backdropURL = backdropURL
        self.title = title
        self.onPlayTrailer = onPlayTrailer
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            FlickerSectionHeader(title: "Official Trailer")
            
            Button(action: onPlayTrailer) {
                GeometryReader { geo in
                    ZStack {
                        // Trailer thumbnail
                        if let backdropURL {
                            AsyncImage(url: backdropURL) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: geo.size.width, height: 190)
                                        .clipped()
                                default:
                                    FlickerColors.surfaceCard
                                        .frame(width: geo.size.width, height: 190)
                                }
                            }
                        } else {
                            FlickerColors.surfaceCard
                                .frame(width: geo.size.width, height: 190)
                        }
                        
                        // Dark dim overlay
                        Color.black.opacity(0.35)
                        
                        // Play Trailer Button in Center
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: FlickerIcons.play)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(FlickerColors.textPrimary)
                            
                            Text("Watch Official Trailer")
                                .font(FlickerTypography.titleSmall)
                                .foregroundStyle(FlickerColors.textPrimary)
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                        .padding(.vertical, FlickerSpacing.medium)
                        .background(FlickerColors.surfaceGlass)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.full))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.full)
                                .stroke(Color.white.opacity(0.25), lineWidth: 1)
                        )
                        .flickerShadow(FlickerShadows.card)
                    }
                }
                .frame(height: 190)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.large))
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.large)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
                .padding(.horizontal, FlickerSpacing.large)
            }
            .buttonStyle(FlickerCardPressStyle())
            .accessibilityLabel("Watch official trailer for \(title)")
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        TrailerSection(
            backdropURL: MockData.dunePartTwo.backdropURL,
            title: MockData.dunePartTwo.title,
            onPlayTrailer: {}
        )
    }
}
