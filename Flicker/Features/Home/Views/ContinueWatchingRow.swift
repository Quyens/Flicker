import SwiftUI

/// Horizontal carousel displaying user playback progress for Continue Watching (ROADMAP Phase 9).
public struct ContinueWatchingRow: View {
    private let items: [WatchHistoryItem]
    private let onResumeAction: (WatchHistoryItem) -> Void
    private let onRemoveAction: ((WatchHistoryItem) -> Void)?
    
    public init(
        items: [WatchHistoryItem],
        onResumeAction: @escaping (WatchHistoryItem) -> Void,
        onRemoveAction: ((WatchHistoryItem) -> Void)? = nil
    ) {
        self.items = items
        self.onResumeAction = onResumeAction
        self.onRemoveAction = onRemoveAction
    }
    
    @ViewBuilder
    public var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                FlickerSectionHeader(title: "Continue Watching")
                
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: FlickerSpacing.medium) {
                        ForEach(items) { item in
                            continueWatchingCard(item)
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
        }
    }
    
    @ViewBuilder
    private func continueWatchingCard(_ item: WatchHistoryItem) -> some View {
        Button(action: { onResumeAction(item) }) {
            VStack(alignment: .leading, spacing: FlickerSpacing.xxSmall) {
                // Card Media Container (16:9 ratio)
                ZStack(alignment: .center) {
                    // Backdrop or Poster representation
                    if let backdropURL = item.movie.backdropURL {
                        FlickerAsyncImage(
                            url: backdropURL,
                            contentMode: .fill,
                            placeholder: {
                                FlickerColors.surfaceCard
                                    .overlay(
                                        ProgressView()
                                            .tint(FlickerColors.brandPrimary)
                                    )
                            },
                            failure: {
                                FlickerColors.surfaceCard
                                    .overlay(
                                        Image(systemName: "film")
                                            .font(.system(size: 24))
                                            .foregroundStyle(FlickerColors.textTertiary)
                                    )
                            }
                        )
                        .frame(width: 220, height: 124)
                        .clipped()
                    } else {
                        FlickerColors.surfaceCard
                    }
                    
                    // Dark dim overlay
                    Color.black.opacity(0.35)
                    
                    // Play icon circle badge
                    Circle()
                        .fill(FlickerColors.surfaceGlass)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: FlickerIcons.play)
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(FlickerColors.textPrimary)
                                .offset(x: 1.5)
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    
                    // Top-right close button to remove from Continue Watching (ROADMAP Phase 9)
                    if let onRemoveAction {
                        VStack {
                            HStack {
                                Spacer()
                                Button {
                                    onRemoveAction(item)
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(FlickerColors.textPrimary)
                                        .frame(width: 24, height: 24)
                                        .background(Color.black.opacity(0.65))
                                        .clipShape(Circle())
                                }
                                .accessibilityLabel("Remove \(item.movie.title) from Continue Watching")
                                .padding(FlickerSpacing.xSmall)
                            }
                            Spacer()
                        }
                    }
                }
                .frame(width: 220, height: 124)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                .overlay(
                    // Progress Bar at Bottom of Thumbnail
                    VStack {
                        Spacer()
                        GeometryReader { proxy in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.black.opacity(0.6))
                                    .frame(height: 4)
                                
                                Rectangle()
                                    .fill(FlickerColors.brandPrimary)
                                    .frame(width: proxy.size.width * CGFloat(item.progressPercentage), height: 4)
                            }
                        }
                        .frame(height: 4)
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.medium)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
                
                // Title and Remaining Time
                HStack {
                    Text(item.movie.title)
                        .font(FlickerTypography.titleSmall)
                        .foregroundStyle(FlickerColors.textPrimary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Text(item.formattedRemainingTime)
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textSecondary)
                }
                .frame(width: 220)
                .padding(.top, FlickerSpacing.xxSmall)
            }
        }
        .buttonStyle(FlickerCardPressStyle())
        .accessibilityLabel("Resume \(item.movie.title), \(item.formattedRemainingTime)")
    }
}
