import SwiftUI

/// Gesture and control overlay for playback interactions (Play/Pause, Seek, Tracks, Fullscreen).
public struct PlayerControlsOverlay: View {
    @Bindable var viewModel: PlayerViewModel
    private let onDismiss: () -> Void
    private let onToggleFullscreen: () -> Void
    
    public init(
        viewModel: PlayerViewModel,
        onDismiss: @escaping () -> Void,
        onToggleFullscreen: @escaping () -> Void
    ) {
        self.viewModel = viewModel
        self.onDismiss = onDismiss
        self.onToggleFullscreen = onToggleFullscreen
    }
    
    public var body: some View {
        ZStack {
            // Dark vignette background for controls legibility
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack {
                // 1. Top Bar
                topControlsBar
                
                Spacer()
                
                // 2. Center Transport Controls (Rewind 10s, Play/Pause, Forward 10s)
                centerTransportControls
                
                Spacer()
                
                // 3. Bottom Progress & Seek Bar
                bottomProgressControls
            }
            .padding(.horizontal, FlickerSpacing.large)
            .padding(.vertical, FlickerSpacing.medium)
        }
    }
    
    // MARK: - Top Bar
    private var topControlsBar: some View {
        HStack(spacing: FlickerSpacing.medium) {
            // Back button
            Button(action: onDismiss) {
                Image(systemName: FlickerIcons.chevronLeft)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Exit player")
            
            // Movie Title
            if let title = viewModel.movie?.title {
                Text(title)
                    .font(FlickerTypography.titleSmall)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Subtitles and Quality Button
            Button(action: { viewModel.showTrackSelectionSheet = true }) {
                Image(systemName: FlickerIcons.subtitles)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 44, height: 44)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Audio and Subtitles settings")
        }
    }
    
    // MARK: - Center Controls
    private var centerTransportControls: some View {
        HStack(spacing: FlickerSpacing.xxxLarge) {
            // Backward 10s
            Button(action: {
                viewModel.playerManager.seekRelative(seconds: -10)
                viewModel.scheduleControlsAutoHide()
            }) {
                Image(systemName: FlickerIcons.backward10)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 56, height: 56)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Rewind 10 seconds")
            .accessibilityHint("Rewinds playback by 10 seconds")
            
            // Play / Pause Large Center Button
            Button(action: {
                viewModel.playerManager.togglePlayPause()
                viewModel.scheduleControlsAutoHide()
            }) {
                ZStack {
                    Circle()
                        .fill(FlickerColors.brandPrimary)
                        .frame(width: 76, height: 76)
                        .flickerShadow(FlickerShadows.glow)
                    
                    Image(systemName: viewModel.playerManager.state.isPlaying ? FlickerIcons.pause : FlickerIcons.play)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(FlickerColors.textPrimary)
                        .offset(x: viewModel.playerManager.state.isPlaying ? 0 : 2)
                }
            }
            .buttonStyle(FlickerPressableButtonStyle(style: .primary))
            .accessibilityLabel(viewModel.playerManager.state.isPlaying ? "Pause" : "Play")
            .accessibilityHint("Toggles video playback")
            
            // Forward 10s
            Button(action: {
                viewModel.playerManager.seekRelative(seconds: 10)
                viewModel.scheduleControlsAutoHide()
            }) {
                Image(systemName: FlickerIcons.forward10)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 56, height: 56)
                    .background(FlickerColors.surfaceGlass)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Forward 10 seconds")
            .accessibilityHint("Fast forwards playback by 10 seconds")
        }
    }
    
    // MARK: - Bottom Bar
    private var bottomProgressControls: some View {
        VStack(spacing: FlickerSpacing.xxSmall) {
            // Interactive Slider (Seek Bar)
            Slider(
                value: Binding(
                    get: {
                        viewModel.isSeeking ? viewModel.seekSliderValue : viewModel.playerManager.progress.currentTime
                    },
                    set: { newValue in
                        viewModel.seekSliderValue = newValue
                    }
                ),
                in: 0...max(1.0, viewModel.playerManager.progress.duration),
                onEditingChanged: { isEditing in
                    if isEditing {
                        viewModel.onSeekStarted()
                    } else {
                        viewModel.onSeekEnded()
                    }
                }
            )
            .tint(FlickerColors.brandPrimary)
            .accessibilityLabel("Playback progress")
            .accessibilityValue("\(viewModel.playerManager.progress.formattedCurrentTime) of \(viewModel.playerManager.progress.formattedDuration)")
            .accessibilityAdjustableAction { direction in
                switch direction {
                case .increment:
                    viewModel.playerManager.seekRelative(seconds: 15)
                case .decrement:
                    viewModel.playerManager.seekRelative(seconds: -15)
                @unknown default:
                    break
                }
            }
            
            // Times & Fullscreen Button
            HStack {
                Text(
                    viewModel.isSeeking
                        ? PlaybackProgress.formatTime(seconds: viewModel.seekSliderValue)
                        : viewModel.playerManager.progress.formattedCurrentTime
                )
                .font(FlickerTypography.caption)
                .foregroundStyle(FlickerColors.textPrimary)
                
                Spacer()
                
                Text(viewModel.playerManager.progress.formattedRemainingTime)
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
                
                // Fullscreen Button
                Button(action: onToggleFullscreen) {
                    Image(systemName: FlickerIcons.fullScreen)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(FlickerColors.textPrimary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Toggle aspect ratio")
                .accessibilityHint("Switches between aspect fit and fullscreen crop")
            }
        }
    }
}
