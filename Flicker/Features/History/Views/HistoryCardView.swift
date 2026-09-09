import SwiftUI

/// Card view presenting a watched movie in History with progress bar, remaining time, and resume action (ROADMAP Phase 9).
public struct HistoryCardView: View {
    let item: WatchHistoryItem
    let onResume: () -> Void
    let onRemove: () -> Void
    
    public init(
        item: WatchHistoryItem,
        onResume: @escaping () -> Void,
        onRemove: @escaping () -> Void
    ) {
        self.item = item
        self.onResume = onResume
        self.onRemove = onRemove
    }
    
    public var body: some View {
        HStack(spacing: FlickerSpacing.medium) {
            // 16:9 Thumbnail with Play Badge and Progress Bar
            Button(action: onResume) {
                ZStack(alignment: .center) {
                    if let backdropURL = item.movie.backdropURL {
                        AsyncImage(url: backdropURL) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 130, height: 75)
                                    .clipped()
                            default:
                                FlickerColors.surfaceCard
                            }
                        }
                    } else {
                        FlickerColors.surfaceCard
                    }
                    
                    Color.black.opacity(0.3)
                    
                    Circle()
                        .fill(FlickerColors.surfaceGlass)
                        .frame(width: 36, height: 36)
                        .overlay(
                            Image(systemName: FlickerIcons.play)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(FlickerColors.textPrimary)
                                .offset(x: 1)
                        )
                }
                .frame(width: 130, height: 75)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                .overlay(
                    // Progress Bar
                    VStack {
                        Spacer()
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.black.opacity(0.6))
                                    .frame(height: 3)
                                
                                Rectangle()
                                    .fill(FlickerColors.brandPrimary)
                                    .frame(width: proxy.size.width * CGFloat(item.progressPercentage), height: 3)
                            }
                        }
                        .frame(height: 3)
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.small)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            
            // Metadata
            VStack(alignment: .leading, spacing: 4) {
                Text(item.movie.title)
                    .font(FlickerTypography.titleSmall)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .lineLimit(1)
                
                Text("\(Int(item.progressPercentage * 100))% completed • \(item.formattedRemainingTime)")
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
                
                Text("Watched \(formattedDate(item.lastWatchedDate))")
                    .font(.system(size: 11))
                    .foregroundStyle(FlickerColors.textTertiary)
            }
            
            Spacer()
            
            // Remove Button
            Button(action: onRemove) {
                Image(systemName: "trash")
                    .font(.system(size: 14))
                    .foregroundStyle(FlickerColors.textTertiary)
                    .frame(width: 36, height: 36)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Remove \(item.movie.title) from history")
        }
        .padding(FlickerSpacing.small)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
