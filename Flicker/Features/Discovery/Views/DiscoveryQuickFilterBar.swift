import SwiftUI

/// Horizontal scrolling category tabs and quick genre chips for the Discovery feed.
public struct DiscoveryQuickFilterBar: View {
    let selectedCategory: DiscoveryCategory
    let selectedGenre: Genre?
    let availableGenres: [Genre]
    let onSelectCategory: (DiscoveryCategory) -> Void
    let onSelectGenre: (Genre) -> Void
    
    public init(
        selectedCategory: DiscoveryCategory,
        selectedGenre: Genre?,
        availableGenres: [Genre],
        onSelectCategory: @escaping (DiscoveryCategory) -> Void,
        onSelectGenre: @escaping (Genre) -> Void
    ) {
        self.selectedCategory = selectedCategory
        self.selectedGenre = selectedGenre
        self.availableGenres = availableGenres
        self.onSelectCategory = onSelectCategory
        self.onSelectGenre = onSelectGenre
    }
    
    public var body: some View {
        VStack(spacing: FlickerSpacing.small) {
            // Category Tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FlickerSpacing.xSmall) {
                    ForEach(DiscoveryCategory.allCases) { category in
                        categoryButton(category)
                    }
                }
                .padding(.horizontal, FlickerSpacing.medium)
            }
            
            // Quick Genre Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FlickerSpacing.xSmall) {
                    ForEach(availableGenres) { genre in
                        genreChip(genre)
                    }
                }
                .padding(.horizontal, FlickerSpacing.medium)
            }
        }
    }
    
    private func categoryButton(_ category: DiscoveryCategory) -> some View {
        let isSelected = selectedCategory == category
        
        return Button {
            onSelectCategory(category)
        } label: {
            HStack(spacing: 6) {
                Image(systemName: category.iconName)
                    .font(.system(size: 13, weight: .bold))
                Text(category.rawValue)
                    .font(FlickerTypography.caption.weight(.bold))
            }
            .foregroundColor(isSelected ? .white : FlickerColors.textSecondary)
            .padding(.horizontal, FlickerSpacing.medium)
            .padding(.vertical, 8)
            .background(
                Group {
                    if isSelected {
                        LinearGradient(
                            colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        FlickerColors.surfaceCard
                    }
                }
            )
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(
                        isSelected ? Color.clear : FlickerColors.borderSubtle,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
    
    private func genreChip(_ genre: Genre) -> some View {
        let isSelected = selectedGenre?.id == genre.id
        
        return Button {
            onSelectGenre(genre)
        } label: {
            Text(genre.name)
                .font(FlickerTypography.caption)
                .foregroundColor(isSelected ? FlickerColors.brandPrimary : FlickerColors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected
                    ? FlickerColors.brandPrimary.opacity(0.18)
                    : FlickerColors.surfaceGlass
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(
                            isSelected ? FlickerColors.brandPrimary.opacity(0.8) : FlickerColors.borderSubtle,
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
}
