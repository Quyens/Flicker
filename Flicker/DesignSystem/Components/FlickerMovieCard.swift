import SwiftUI

/// Flicker standardized movie card displaying poster, title, rating, and metadata.
public struct FlickerMovieCard: View {
    private let title: String
    private let posterURL: URL?
    private let rating: Double?
    private let releaseYear: String?
    private let genre: String?
    private let width: CGFloat
    private let action: () -> Void
    
    public init(
        title: String,
        posterURL: URL? = nil,
        rating: Double? = nil,
        releaseYear: String? = nil,
        genre: String? = nil,
        width: CGFloat = 140,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.posterURL = posterURL
        self.rating = rating
        self.releaseYear = releaseYear
        self.genre = genre
        self.width = width
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                // Poster with rating badge overlay
                ZStack(alignment: .topTrailing) {
                    FlickerPoster(imageURL: posterURL, title: title)
                        .frame(width: width)
                    
                    if let rating {
                        FlickerBadge(.rating(score: rating))
                            .padding(FlickerSpacing.xSmall)
                    }
                }
                
                // Title
                Text(title)
                    .font(FlickerTypography.titleSmall)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .lineLimit(1)
                    .frame(width: width, alignment: .leading)
                
                // Metadata row (Year • Genre)
                HStack(spacing: FlickerSpacing.xxSmall) {
                    if let releaseYear {
                        Text(releaseYear)
                            .font(FlickerTypography.caption)
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                    if releaseYear != nil && genre != nil {
                        Text("•")
                            .font(FlickerTypography.caption)
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                    if let genre {
                        Text(genre)
                            .font(FlickerTypography.caption)
                            .foregroundStyle(FlickerColors.textTertiary)
                            .lineLimit(1)
                    }
                }
                .frame(width: width, alignment: .leading)
            }
        }
        .buttonStyle(FlickerCardPressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityText)
        .accessibilityHint("Double tap to view movie details and play")
        .accessibilityAddTraits(.isButton)
    }
    
    private var accessibilityText: String {
        var text = title
        if let rating {
            text += ", Rating \(String(format: "%.1f", rating))"
        }
        if let releaseYear {
            text += ", Released \(releaseYear)"
        }
        if let genre {
            text += ", Genre \(genre)"
        }
        return text
    }
}

/// Custom button style for movie cards giving a smooth lift/press animation, respecting Reduce Motion (AGENTS.md Section 17).
public struct FlickerCardPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(reduceMotion ? 1.0 : (configuration.isPressed ? 0.95 : 1.0))
            .opacity(configuration.isPressed ? 0.85 : 1.0)
            .animation(reduceMotion ? .none : .spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HStack(spacing: FlickerSpacing.medium) {
            FlickerMovieCard(
                title: "Dune: Part Two",
                rating: 8.7,
                releaseYear: "2024",
                genre: "Sci-Fi"
            ) {}
            
            FlickerMovieCard(
                title: "Oppenheimer",
                rating: 8.9,
                releaseYear: "2023",
                genre: "Drama"
            ) {}
        }
        .padding()
    }
}
