import SwiftUI

/// Premium cinematic search bar with clear button, debounce typing, and filter modal trigger (ROADMAP Phase 7).
public struct SearchBarView: View {
    @Binding var query: String
    let isFilterActive: Bool
    let onFilterTap: () -> Void
    let onClearTap: () -> Void
    
    @FocusState private var isFocused: Bool
    
    public init(
        query: Binding<String>,
        isFilterActive: Bool,
        onFilterTap: @escaping () -> Void,
        onClearTap: @escaping () -> Void
    ) {
        self._query = query
        self.isFilterActive = isFilterActive
        self.onFilterTap = onFilterTap
        self.onClearTap = onClearTap
    }
    
    public var body: some View {
        HStack(spacing: FlickerSpacing.small) {
            // Search Input Container
            HStack(spacing: FlickerSpacing.small) {
                Image(systemName: FlickerIcons.search)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isFocused ? FlickerColors.brandPrimary : FlickerColors.textTertiary)
                    .animation(.easeInOut(duration: 0.2), value: isFocused)
                
                TextField("Search movies, genres, actors...", text: $query)
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .focused($isFocused)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                
                if !query.isEmpty {
                    Button(action: {
                        onClearTap()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityLabel("Clear search")
                }
            }
            .padding(.horizontal, FlickerSpacing.medium)
            .padding(.vertical, 12)
            .background(FlickerColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(
                        isFocused ? FlickerColors.brandPrimary.opacity(0.6) : FlickerColors.borderSubtle,
                        lineWidth: 1
                    )
            )
            
            // Filter Button
            Button(action: onFilterTap) {
                ZStack(alignment: .topTrailing) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 22, weight: .medium))
                        .foregroundStyle(isFilterActive ? FlickerColors.brandPrimary : FlickerColors.textSecondary)
                        .frame(width: 44, height: 44)
                        .background(isFilterActive ? FlickerColors.brandPrimary.opacity(0.15) : FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(isFilterActive ? FlickerColors.brandPrimary : FlickerColors.borderSubtle, lineWidth: 1)
                        )
                    
                    if isFilterActive {
                        Circle()
                            .fill(FlickerColors.brandPrimary)
                            .frame(width: 8, height: 8)
                            .offset(x: -6, y: 6)
                    }
                }
            }
            .accessibilityLabel("Search Filters")
        }
    }
}
