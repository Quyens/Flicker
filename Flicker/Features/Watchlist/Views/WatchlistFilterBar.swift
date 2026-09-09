import SwiftUI

/// Filter bar providing genre filter chips and sorting dropdown menu for Watchlist (ROADMAP Phase 8).
public struct WatchlistFilterBar: View {
    let availableGenres: [Genre]
    @Binding var selectedGenreId: Int?
    @Binding var sortOption: WatchlistSortOption
    
    public init(
        availableGenres: [Genre],
        selectedGenreId: Binding<Int?>,
        sortOption: Binding<WatchlistSortOption>
    ) {
        self.availableGenres = availableGenres
        self._selectedGenreId = selectedGenreId
        self._sortOption = sortOption
    }
    
    public var body: some View {
        HStack(spacing: FlickerSpacing.small) {
            // Genre Filter Chips Carousel
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FlickerSpacing.xSmall) {
                    filterChip(title: "All", isSelected: selectedGenreId == nil) {
                        selectedGenreId = nil
                    }
                    
                    ForEach(availableGenres) { genre in
                        filterChip(
                            title: genre.name,
                            isSelected: selectedGenreId == genre.id
                        ) {
                            if selectedGenreId == genre.id {
                                selectedGenreId = nil
                            } else {
                                selectedGenreId = genre.id
                            }
                        }
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
            }
            
            // Sort Dropdown Menu
            Menu {
                ForEach(WatchlistSortOption.allCases) { option in
                    Button {
                        sortOption = option
                    } label: {
                        HStack {
                            Label(option.rawValue, systemImage: option.systemIcon)
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: FlickerSpacing.xxSmall) {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.system(size: 13, weight: .semibold))
                    Image(systemName: sortOption.systemIcon)
                        .font(.system(size: 11))
                }
                .foregroundStyle(FlickerColors.textPrimary)
                .frame(width: 40, height: 32)
                .background(FlickerColors.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.small)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
            }
            .padding(.trailing, FlickerSpacing.large)
        }
    }
    
    @ViewBuilder
    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FlickerTypography.caption.weight(isSelected ? .bold : .medium))
                .foregroundStyle(isSelected ? FlickerColors.textPrimary : FlickerColors.textSecondary)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, 6)
                .background(isSelected ? FlickerColors.brandPrimary : FlickerColors.surfaceCard)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? FlickerColors.brandPrimary : FlickerColors.borderSubtle, lineWidth: 1)
                )
        }
    }
}
