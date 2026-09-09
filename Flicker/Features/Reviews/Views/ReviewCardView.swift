import SwiftUI

/// Cinematic card displaying a community review, spoiler mask, likes, and actions.
public struct ReviewCardView: View {
    let review: Review
    let isCurrentUser: Bool
    let onToggleLike: () -> Void
    let onEdit: (() -> Void)?
    let onDelete: (() -> Void)?
    let onReport: (() -> Void)?
    
    @State private var isSpoilerRevealed: Bool = false
    
    public init(
        review: Review,
        isCurrentUser: Bool = false,
        onToggleLike: @escaping () -> Void,
        onEdit: (() -> Void)? = nil,
        onDelete: (() -> Void)? = nil,
        onReport: (() -> Void)? = nil
    ) {
        self.review = review
        self.isCurrentUser = isCurrentUser
        self.onToggleLike = onToggleLike
        self.onEdit = onEdit
        self.onDelete = onDelete
        self.onReport = onReport
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            // Header: Author Avatar, Name, Rating & Menu
            HStack(spacing: FlickerSpacing.small) {
                avatarView
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(review.authorName)
                            .font(FlickerTypography.bodyMedium.weight(.bold))
                            .foregroundColor(FlickerColors.textPrimary)
                        
                        if isCurrentUser {
                            Text("YOU")
                                .font(FlickerTypography.badge)
                                .foregroundColor(FlickerColors.brandPrimary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1.5)
                                .background(FlickerColors.brandPrimary.opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    
                    HStack(spacing: 4) {
                        starsView
                        
                        Text("•")
                            .font(.system(size: 8))
                            .foregroundColor(FlickerColors.textTertiary)
                        
                        Text(review.formattedDate)
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textTertiary)
                        
                        if review.updatedAt != nil {
                            Text("(edited)")
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textTertiary)
                        }
                    }
                }
                
                Spacer()
                
                // More Menu
                Menu {
                    if isCurrentUser {
                        if let onEdit {
                            Button(action: onEdit) {
                                Label("Edit Review", systemImage: "pencil")
                            }
                        }
                        if let onDelete {
                            Button(role: .destructive, action: onDelete) {
                                Label("Delete Review", systemImage: "trash")
                            }
                        }
                    } else {
                        if let onReport {
                            Button(role: .destructive, action: onReport) {
                                Label("Report Review", systemImage: "flag")
                            }
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(FlickerColors.textTertiary)
                        .frame(width: 28, height: 28)
                }
            }
            
            // Headline Title
            Text(review.title)
                .font(FlickerTypography.bodyMedium.weight(.bold))
                .foregroundColor(FlickerColors.textPrimary)
            
            // Content Body with Spoiler Masking
            if review.containsSpoilers && !isSpoilerRevealed {
                spoilerMaskView
            } else {
                Text(review.content)
                    .font(FlickerTypography.bodySmall)
                    .foregroundColor(FlickerColors.textSecondary)
                    .lineSpacing(3)
            }
            
            // Bottom Action Row (Like Button)
            HStack {
                Button(action: onToggleLike) {
                    HStack(spacing: 5) {
                        Image(systemName: review.isLikedByCurrentUser ? "heart.fill" : "heart")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(review.isLikedByCurrentUser ? FlickerColors.brandPrimary : FlickerColors.textSecondary)
                        
                        Text("\(review.likesCount)")
                            .font(FlickerTypography.caption.weight(.bold))
                            .foregroundColor(review.isLikedByCurrentUser ? FlickerColors.brandPrimary : FlickerColors.textSecondary)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        review.isLikedByCurrentUser
                        ? FlickerColors.brandPrimary.opacity(0.12)
                        : FlickerColors.surfaceGlass
                    )
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                if review.containsSpoilers {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 11))
                        Text("Spoiler")
                            .font(FlickerTypography.caption)
                    }
                    .foregroundColor(FlickerColors.warning)
                }
            }
            .padding(.top, 4)
        }
        .padding(FlickerSpacing.medium)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
    
    // MARK: - Subviews
    
    private var avatarView: some View {
        ZStack {
            Circle()
                .fill(FlickerColors.surfaceGlass)
                .frame(width: 40, height: 40)
            
            if let avatarURL = review.authorAvatarURL {
                AsyncImage(url: avatarURL) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        initialsView
                    }
                }
                .frame(width: 40, height: 40)
                .clipShape(Circle())
            } else {
                initialsView
            }
        }
    }
    
    private var initialsView: some View {
        Text(review.authorName.prefix(1).uppercased())
            .font(FlickerTypography.bodySmall.weight(.bold))
            .foregroundColor(FlickerColors.brandPrimary)
    }
    
    private var starsView: some View {
        HStack(spacing: 2) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= Int(review.rating.rounded()) ? "star.fill" : "star")
                    .font(.system(size: 11))
                    .foregroundColor(star <= Int(review.rating.rounded()) ? FlickerColors.brandSecondary : FlickerColors.textTertiary)
            }
        }
    }
    
    private var spoilerMaskView: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isSpoilerRevealed = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "eye.slash.fill")
                    .foregroundColor(FlickerColors.warning)
                Text("This review contains spoilers. Tap to reveal.")
                    .font(FlickerTypography.caption.weight(.medium))
                    .foregroundColor(FlickerColors.textSecondary)
                Spacer()
            }
            .padding(FlickerSpacing.small)
            .frame(maxWidth: .infinity)
            .background(FlickerColors.surfaceGlass)
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.small)
                    .stroke(FlickerColors.warning.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
