import SwiftUI

/// Card view presenting an individual movie in the user's Watchlist with quick remove and metadata (ROADMAP Phase 8).
public struct WatchlistCardView: View {
    let item: WatchlistItem
    let onSelect: () -> Void
    let onRemove: () -> Void
    
    public init(
        item: WatchlistItem,
        onSelect: @escaping () -> Void,
        onRemove: @escaping () -> Void
    ) {
        self.item = item
        self.onSelect = onSelect
        self.onRemove = onRemove
    }
    
    public var body: some View {
        Button(action: onSelect) {
            HStack(spacing: FlickerSpacing.medium) {
                // Movie Poster (2:3 aspect ratio)
                ZStack(alignment: .topTrailing) {
                    FlickerPoster(imageURL: item.movie.posterURL, title: item.movie.title)
                        .frame(width: 85, height: 125)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                    
                    FlickerBadge(.rating(score: item.movie.rating))
                        .scaleEffect(0.85)
                        .padding(FlickerSpacing.xxSmall)
                }
                
                // Metadata Column
                VStack(alignment: .leading, spacing: FlickerSpacing.xxSmall) {
                    Text(item.movie.title)
                        .font(FlickerTypography.titleSmall)
                        .foregroundStyle(FlickerColors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack(spacing: FlickerSpacing.xxSmall) {
                        Text(item.movie.releaseYear)
                            .font(FlickerTypography.caption)
                            .foregroundStyle(FlickerColors.textTertiary)
                        
                        if let firstGenre = item.movie.genres.first?.name {
                            Text("•")
                                .font(FlickerTypography.caption)
                                .foregroundStyle(FlickerColors.textTertiary)
                            Text(firstGenre)
                                .font(FlickerTypography.caption)
                                .foregroundStyle(FlickerColors.textTertiary)
                        }
                    }
                    
                    if let runtime = item.movie.runtimeMinutes {
                        Text("\(runtime) min")
                            .font(FlickerTypography.caption)
                            .foregroundStyle(FlickerColors.textTertiary)
                    }
                    
                    Spacer()
                    
                    // Added Date Metadata
                    Text("Added \(formattedDate(item.addedAt))")
                        .font(.system(size: 11))
                        .foregroundStyle(FlickerColors.textTertiary.opacity(0.8))
                }
                .padding(.vertical, FlickerSpacing.xxSmall)
                
                Spacer()
                
                // Quick Remove Button
                Button(action: onRemove) {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(FlickerColors.brandPrimary)
                        .frame(width: 36, height: 36)
                        .background(FlickerColors.brandPrimary.opacity(0.12))
                        .clipShape(Circle())
                }
                .accessibilityLabel("Remove from Watchlist")
            }
            .padding(FlickerSpacing.small)
            .background(FlickerColors.surfaceCard)
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
