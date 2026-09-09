import SwiftUI

/// Modal sheet for selecting video resolution quality and subtitle tracks.
public struct PlayerTrackSelectionSheet: View {
    @Bindable var playerManager: PlayerManager
    @Environment(\.dismiss) private var dismiss
    
    public init(playerManager: PlayerManager) {
        self.playerManager = playerManager
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                FlickerColors.backgroundSecondary.ignoresSafeArea()
                
                List {
                    // Quality Selection Section
                    Section("Video Quality") {
                        ForEach(playerManager.availableQualities) { quality in
                            Button(action: {
                                playerManager.selectQuality(quality)
                            }) {
                                HStack {
                                    Text(quality.name)
                                        .font(FlickerTypography.bodyMedium)
                                        .foregroundStyle(FlickerColors.textPrimary)
                                    
                                    Spacer()
                                    
                                    if playerManager.selectedQuality == quality {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(FlickerColors.brandPrimary)
                                    }
                                }
                            }
                            .listRowBackground(FlickerColors.surfaceCard)
                        }
                    }
                    
                    // Subtitles Selection Section
                    Section("Subtitles") {
                        ForEach(playerManager.availableSubtitles) { subtitle in
                            Button(action: {
                                playerManager.selectSubtitle(subtitle)
                            }) {
                                HStack {
                                    Text(subtitle.name)
                                        .font(FlickerTypography.bodyMedium)
                                        .foregroundStyle(FlickerColors.textPrimary)
                                    
                                    Spacer()
                                    
                                    if playerManager.selectedSubtitle == subtitle {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundStyle(FlickerColors.brandPrimary)
                                    }
                                }
                            }
                            .listRowBackground(FlickerColors.surfaceCard)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Playback Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(FlickerColors.brandGlow)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
