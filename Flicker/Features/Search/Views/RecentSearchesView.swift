import SwiftUI

/// View displaying recent search query history with tap-to-search and remove actions (ROADMAP Phase 7).
public struct RecentSearchesView: View {
    let recentSearches: [String]
    let onSelect: (String) -> Void
    let onRemove: (String) -> Void
    let onClearAll: () -> Void
    
    public init(
        recentSearches: [String],
        onSelect: @escaping (String) -> Void,
        onRemove: @escaping (String) -> Void,
        onClearAll: @escaping () -> Void
    ) {
        self.recentSearches = recentSearches
        self.onSelect = onSelect
        self.onRemove = onRemove
        self.onClearAll = onClearAll
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            if !recentSearches.isEmpty {
                // Header with Clear All
                HStack {
                    HStack(spacing: FlickerSpacing.xxSmall) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(FlickerColors.brandPrimary)
                        
                        Text("Recent Searches")
                            .font(FlickerTypography.titleSmall)
                            .foregroundStyle(FlickerColors.textPrimary)
                    }
                    
                    Spacer()
                    
                    Button(action: onClearAll) {
                        Text("Clear All")
                            .font(FlickerTypography.caption.weight(.medium))
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
                
                // List of Recent Search Items
                VStack(spacing: FlickerSpacing.xxSmall) {
                    ForEach(recentSearches, id: \.self) { term in
                        HStack(spacing: FlickerSpacing.medium) {
                            Button(action: { onSelect(term) }) {
                                HStack(spacing: FlickerSpacing.small) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 13))
                                        .foregroundStyle(FlickerColors.textTertiary)
                                    
                                    Text(term)
                                        .font(FlickerTypography.bodyMedium)
                                        .foregroundStyle(FlickerColors.textSecondary)
                                    
                                    Spacer()
                                }
                            }
                            
                            Button(action: { onRemove(term) }) {
                                Image(systemName: "xmark")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(FlickerColors.textTertiary)
                                    .frame(width: 28, height: 28)
                            }
                            .accessibilityLabel("Remove \(term) from history")
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                        .padding(.vertical, FlickerSpacing.xSmall)
                    }
                }
            } else {
                // Empty History Prompt / Discovery Ideas
                VStack(spacing: FlickerSpacing.medium) {
                    Spacer(minLength: 40)
                    Image(systemName: "sparkle.magnifyingglass")
                        .font(.system(size: 40))
                        .foregroundStyle(FlickerColors.brandPrimary.opacity(0.6))
                    
                    Text("Search for Movies & Stars")
                        .font(FlickerTypography.titleSmall)
                        .foregroundStyle(FlickerColors.textPrimary)
                    
                    Text("Find movies by title, actors, directors, or browse using the filter button above.")
                        .font(FlickerTypography.bodySmall)
                        .foregroundStyle(FlickerColors.textTertiary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, FlickerSpacing.xLarge)
                    
                    Spacer(minLength: 40)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}
