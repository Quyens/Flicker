import SwiftUI

/// Horizontal row of selectable genre pill chips for genre browsing (ROADMAP 3.5).
public struct GenreFilterRow: View {
    private let genres: [Genre]
    private let selectedGenre: Genre?
    private let onSelectGenre: (Genre?) -> Void
    
    public init(
        genres: [Genre],
        selectedGenre: Genre?,
        onSelectGenre: @escaping (Genre?) -> Void
    ) {
        self.genres = genres
        self.selectedGenre = selectedGenre
        self.onSelectGenre = onSelectGenre
    }
    
    @ViewBuilder
    public var body: some View {
        if !genres.isEmpty {
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "Browse by Genre")
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: FlickerSpacing.small) {
                        // "All" chip
                        genreChip(title: "All", isSelected: selectedGenre == nil) {
                            onSelectGenre(nil)
                        }
                        
                        // Individual genre chips
                        ForEach(genres) { genre in
                            genreChip(
                                title: genre.name,
                                isSelected: selectedGenre?.id == genre.id
                            ) {
                                onSelectGenre(genre)
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
        }
    }
    
    @ViewBuilder
    private func genreChip(
        title: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(FlickerTypography.bodySmall.weight(isSelected ? .bold : .medium))
                .foregroundStyle(isSelected ? FlickerColors.textPrimary : FlickerColors.textSecondary)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.small)
                .frame(minHeight: 44)
                .background(isSelected ? FlickerColors.brandPrimary : FlickerColors.surfaceCard)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? FlickerColors.brandGlow : FlickerColors.borderSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .flickerShadow(isSelected ? FlickerShadows.glow : FlickerShadows.card)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .accessibilityLabel("\(title) genre")
        .accessibilityHint(isSelected ? "Selected. Double tap to clear filter." : "Double tap to filter movies by \(title).")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        GenreFilterRow(
            genres: [MockData.sciFi, MockData.action, MockData.drama, MockData.adventure],
            selectedGenre: MockData.sciFi,
            onSelectGenre: { _ in }
        )
    }
}
