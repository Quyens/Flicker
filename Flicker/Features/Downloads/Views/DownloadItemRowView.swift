import SwiftUI

/// Row displaying a downloading or completed title with progress, controls, and offline playback.
public struct DownloadItemRowView: View {
    let item: DownloadItem
    let onPlay: () -> Void
    let onPause: () -> Void
    let onResume: () -> Void
    let onDelete: () -> Void
    
    public init(
        item: DownloadItem,
        onPlay: @escaping () -> Void,
        onPause: @escaping () -> Void,
        onResume: @escaping () -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.item = item
        self.onPlay = onPlay
        self.onPause = onPause
        self.onResume = onResume
        self.onDelete = onDelete
    }
    
    public var body: some View {
        HStack(spacing: FlickerSpacing.medium) {
            // Movie Poster Thumbnail
            FlickerPoster(
                imageURL: item.posterURL,
                title: item.movieTitle,
                cornerRadius: FlickerRadius.small,
                showGradientOverlay: false
            )
            .frame(width: 58, height: 86)
            
            // Middle info and progress
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.movieTitle)
                        .font(FlickerTypography.bodyMedium.weight(.bold))
                        .foregroundColor(FlickerColors.textPrimary)
                        .lineLimit(1)
                    
                    Text(item.quality.shortLabel)
                        .font(FlickerTypography.badge)
                        .foregroundColor(FlickerColors.brandPrimary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(FlickerColors.brandPrimary.opacity(0.15))
                        .clipShape(Capsule())
                }
                
                // Status description
                statusSubtitle
                
                // Progress Bar (if in flight)
                if !item.status.isCompleted {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(FlickerColors.surfaceGlass)
                                .frame(height: 4)
                            
                            Capsule()
                                .fill(
                                    item.status.isPaused
                                    ? FlickerColors.warning
                                    : FlickerColors.brandPrimary
                                )
                                .frame(width: max(0, geo.size.width * CGFloat(item.progress)), height: 4)
                        }
                    }
                    .frame(height: 4)
                    .padding(.top, 4)
                }
            }
            
            Spacer()
            
            // Action button (Play / Pause / Resume)
            trailingActionButton
        }
        .padding(FlickerSpacing.small)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive, action: onDelete) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Subviews
    
    @ViewBuilder
    private var statusSubtitle: some View {
        switch item.status {
        case .queued:
            Text("Waiting in queue...")
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.textTertiary)
        case .downloading:
            Text("\(item.formattedDownloadedSize) / \(item.formattedFileSize) • \(Int(item.progress * 100))%")
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.brandPrimary)
        case .paused:
            Text("Paused • \(Int(item.progress * 100))%")
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.warning)
        case .completed:
            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(FlickerColors.success)
                    .font(.system(size: 11))
                Text("\(item.formattedFileSize) • Ready to watch offline")
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.textSecondary)
            }
        case .failed(let error):
            Text("Failed: \(error)")
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.error)
        }
    }
    
    @ViewBuilder
    private var trailingActionButton: some View {
        if item.status.isCompleted {
            Button(action: onPlay) {
                ZStack {
                    Circle()
                        .fill(FlickerColors.brandPrimary)
                        .frame(width: 38, height: 38)
                    Image(systemName: "play.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .offset(x: 1)
                }
            }
            .buttonStyle(.plain)
        } else if item.status.isDownloading {
            Button(action: onPause) {
                ZStack {
                    Circle()
                        .fill(FlickerColors.surfaceGlass)
                        .frame(width: 36, height: 36)
                    Image(systemName: "pause.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(FlickerColors.textPrimary)
                }
            }
            .buttonStyle(.plain)
        } else if item.status.isPaused {
            Button(action: onResume) {
                ZStack {
                    Circle()
                        .fill(FlickerColors.surfaceGlass)
                        .frame(width: 36, height: 36)
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(FlickerColors.brandPrimary)
                }
            }
            .buttonStyle(.plain)
        }
    }
}
