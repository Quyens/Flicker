import SwiftUI

/// Bottom sheet presenting genre, minimum rating, and release year filters (ROADMAP Phase 7).
public struct SearchFilterSheet: View {
    @Binding var filter: SearchFilter
    let onApply: (SearchFilter) -> Void
    let onDismiss: () -> Void
    
    @State private var draftFilter: SearchFilter
    
    private let availableGenres: [Genre] = [
        MockData.action,
        MockData.sciFi,
        MockData.drama,
        MockData.adventure,
        MockData.thriller,
        MockData.crime,
        MockData.animation
    ]
    
    public init(
        filter: Binding<SearchFilter>,
        onApply: @escaping (SearchFilter) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self._filter = filter
        self._draftFilter = State(initialValue: filter.wrappedValue)
        self.onApply = onApply
        self.onDismiss = onDismiss
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                FlickerColors.backgroundPrimary.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    ScrollView {
                        VStack(alignment: .leading, spacing: FlickerSpacing.xLarge) {
                            // 1. Genres
                            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                                Text("Genre")
                                    .font(FlickerTypography.titleSmall)
                                    .foregroundStyle(FlickerColors.textPrimary)
                                
                                FlowLayout(spacing: FlickerSpacing.small) {
                                    filterChip(
                                        title: "All",
                                        isSelected: draftFilter.genreId == nil
                                    ) {
                                        draftFilter.genreId = nil
                                    }
                                    
                                    ForEach(availableGenres, id: \.id) { genre in
                                        filterChip(
                                            title: genre.name,
                                            isSelected: draftFilter.genreId == genre.id
                                        ) {
                                            if draftFilter.genreId == genre.id {
                                                draftFilter.genreId = nil
                                            } else {
                                                draftFilter.genreId = genre.id
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // 2. Minimum Rating
                            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                                Text("Minimum Rating")
                                    .font(FlickerTypography.titleSmall)
                                    .foregroundStyle(FlickerColors.textPrimary)
                                
                                HStack(spacing: FlickerSpacing.small) {
                                    filterChip(
                                        title: "Any Rating",
                                        isSelected: draftFilter.minRating == nil
                                    ) {
                                        draftFilter.minRating = nil
                                    }
                                    
                                    ForEach(SearchFilter.ratingPresets, id: \.self) { rating in
                                        filterChip(
                                            title: String(format: "★ %.1f+", rating),
                                            isSelected: draftFilter.minRating == rating
                                        ) {
                                            if draftFilter.minRating == rating {
                                                draftFilter.minRating = nil
                                            } else {
                                                draftFilter.minRating = rating
                                            }
                                        }
                                    }
                                }
                            }
                            
                            // 3. Release Year
                            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                                Text("Release Year")
                                    .font(FlickerTypography.titleSmall)
                                    .foregroundStyle(FlickerColors.textPrimary)
                                
                                FlowLayout(spacing: FlickerSpacing.small) {
                                    filterChip(
                                        title: "Any Year",
                                        isSelected: draftFilter.releaseYear == nil
                                    ) {
                                        draftFilter.releaseYear = nil
                                    }
                                    
                                    ForEach(SearchFilter.yearOptions, id: \.self) { year in
                                        filterChip(
                                            title: "\(year)",
                                            isSelected: draftFilter.releaseYear == year
                                        ) {
                                            if draftFilter.releaseYear == year {
                                                draftFilter.releaseYear = nil
                                            } else {
                                                draftFilter.releaseYear = year
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(FlickerSpacing.large)
                    }
                    
                    // Bottom Action Bar
                    VStack(spacing: FlickerSpacing.small) {
                        Divider().background(FlickerColors.divider)
                        
                        HStack(spacing: FlickerSpacing.medium) {
                            FlickerButton(
                                title: "Reset",
                                style: .ghost,
                                size: .medium
                            ) {
                                draftFilter.reset()
                            }
                            .frame(width: 100)
                            
                            FlickerButton(
                                title: "Apply Filters",
                                icon: "checkmark",
                                style: .primary,
                                size: .medium
                            ) {
                                onApply(draftFilter)
                                onDismiss()
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                        .padding(.vertical, FlickerSpacing.medium)
                    }
                    .background(FlickerColors.surfaceCard)
                }
            }
            .navigationTitle("Search Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
    
    @ViewBuilder
    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FlickerTypography.bodySmall.weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? FlickerColors.textPrimary : FlickerColors.textSecondary)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.xSmall)
                .background(isSelected ? FlickerColors.brandPrimary : FlickerColors.surfaceCard)
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? FlickerColors.brandPrimary : FlickerColors.borderSubtle, lineWidth: 1)
                )
        }
    }
}

/// Simple flow layout to arrange chips horizontally and wrap to new lines.
private struct FlowLayout: Layout {
    var spacing: CGFloat
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 0
        var height: CGFloat = 0
        var x: CGFloat = 0
        var y: CGFloat = 0
        var maxHeight: CGFloat = 0
        
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > width && x > 0 {
                x = 0
                y += maxHeight + spacing
                maxHeight = 0
            }
            x += size.width + spacing
            maxHeight = max(maxHeight, size.height)
        }
        height = y + maxHeight
        return CGSize(width: width, height: height)
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var maxHeight: CGFloat = 0
        
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX && x > bounds.minX {
                x = bounds.minX
                y += maxHeight + spacing
                maxHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            maxHeight = max(maxHeight, size.height)
        }
    }
}
