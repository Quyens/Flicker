import SwiftUI

/// Bottom sheet allowing users to pick video download resolution and review storage requirements.
public struct QualitySelectionSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let movie: Movie
    let onConfirm: (DownloadQuality) -> Void
    
    @State private var selectedQuality: DownloadQuality = .hd1080p
    @State private var isPaywallPresented: Bool = false
    
    public init(movie: Movie, onConfirm: @escaping (DownloadQuality) -> Void) {
        self.movie = movie
        self.onConfirm = onConfirm
    }
    
    public var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: FlickerSpacing.large) {
                // Movie Summary Header
                HStack(spacing: FlickerSpacing.medium) {
                    FlickerPoster(
                        imageURL: movie.posterURL,
                        title: movie.title,
                        cornerRadius: FlickerRadius.small,
                        showGradientOverlay: false
                    )
                    .frame(width: 60, height: 90)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(movie.title)
                            .font(FlickerTypography.titleSmall)
                            .foregroundColor(FlickerColors.textPrimary)
                            .lineLimit(1)
                        
                        Text("\(movie.releaseYear) • \(movie.formattedRuntime ?? "")")
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textTertiary)
                        
                        Text("Select download quality for offline viewing:")
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textSecondary)
                            .padding(.top, 4)
                    }
                }
                .padding(.top, FlickerSpacing.small)
                
                // Quality Options
                VStack(spacing: FlickerSpacing.small) {
                    ForEach(DownloadQuality.allCases) { quality in
                        qualityCard(quality)
                    }
                }
                
                Spacer()
                
                // Start Download Button
                Button {
                    if selectedQuality == .uhd4k {
                        Task {
                            let has4K = (try? await AppContainer.shared.subscriptionRepository.checkEntitlement(.ultraHDPlayback)) ?? false
                            if has4K {
                                onConfirm(selectedQuality)
                                dismiss()
                            } else {
                                isPaywallPresented = true
                            }
                        }
                    } else {
                        onConfirm(selectedQuality)
                        dismiss()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.down.circle.fill")
                            .font(.system(size: 16, weight: .bold))
                        Text("Start Download")
                            .font(FlickerTypography.bodyMedium.weight(.bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        LinearGradient(
                            colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                }
                .buttonStyle(.plain)
            }
            .padding(FlickerSpacing.large)
            .background(FlickerColors.backgroundPrimary.ignoresSafeArea())
            .navigationTitle("Download Movie")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(FlickerColors.textSecondary)
                }
            }
        }
        .presentationDetents([.fraction(0.55)])
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $isPaywallPresented) {
            PaywallView()
        }
    }
    
    private func qualityCard(_ quality: DownloadQuality) -> some View {
        let isSelected = selectedQuality == quality
        
        return Button {
            selectedQuality = quality
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(quality.rawValue)
                            .font(FlickerTypography.bodyMedium.weight(.semibold))
                            .foregroundColor(isSelected ? .white : FlickerColors.textPrimary)
                        
                        if quality == .hd1080p {
                            Text("RECOMMENDED")
                                .font(FlickerTypography.badge)
                                .foregroundColor(FlickerColors.brandPrimary)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(FlickerColors.brandPrimary.opacity(0.15))
                                .clipShape(Capsule())
                        } else if quality == .uhd4k {
                            Text("VIP ULTRA")
                                .font(FlickerTypography.badge)
                                .foregroundColor(Color(hex: "F5A623"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color(hex: "F5A623").opacity(0.15))
                                .clipShape(Capsule())
                        }
                    }
                    
                    Text("Approx. \(ByteCountFormatter.string(fromByteCount: quality.estimatedSizeBytes, countStyle: .file))")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textTertiary)
                }
                
                Spacer()
                
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? FlickerColors.brandPrimary : FlickerColors.borderSubtle)
            }
            .padding(FlickerSpacing.medium)
            .background(
                isSelected
                ? FlickerColors.brandPrimary.opacity(0.12)
                : FlickerColors.surfaceCard
            )
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(
                        isSelected ? FlickerColors.brandPrimary.opacity(0.6) : FlickerColors.borderSubtle,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
