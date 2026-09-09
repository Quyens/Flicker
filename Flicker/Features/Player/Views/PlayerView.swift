import SwiftUI

/// Complete fullscreen video player view assembling surface, controls, overlays, and cleanup lifecycle (PHASE 6).
public struct PlayerView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: PlayerViewModel
    @State private var isFullscreenAspectFill = false
    
    public init(movieId: String, viewModel: PlayerViewModel? = nil) {
        let resolvedVM = viewModel ?? PlayerViewModel(movieId: movieId)
        _viewModel = State(initialValue: resolvedVM)
    }
    
    public var body: some View {
        ZStack {
            // Pure black background for movie playback
            Color.black.ignoresSafeArea()
            
            // 1. Video Surface Layer
            VideoSurfaceView(
                player: viewModel.playerManager.player,
                videoGravity: isFullscreenAspectFill ? .resizeAspectFill : .resizeAspect
            )
            .ignoresSafeArea()
            .onTapGesture {
                viewModel.toggleControlsVisibility()
            }
            
            // 2. Buffering / Loading Spinner Overlay
            if viewModel.playerManager.state == .loading || viewModel.playerManager.state == .buffering {
                FlickerLoadingView()
                    .allowsHitTesting(false)
            }
            
            // 3. Playback Error View
            if case .failed(let errorMsg) = viewModel.playerManager.state {
                FlickerErrorView(
                    title: "Playback Error",
                    message: errorMsg
                ) {
                    Task { await viewModel.startSession() }
                }
                .background(Color.black.opacity(0.85).ignoresSafeArea())
            }
            
            // 4. Interactive Controls Overlay (Fades in/out)
            if viewModel.isControlsVisible {
                PlayerControlsOverlay(
                    viewModel: viewModel,
                    onDismiss: {
                        router.pop()
                    },
                    onToggleFullscreen: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            isFullscreenAspectFill.toggle()
                        }
                    }
                )
                .transition(.opacity)
            }
        }
        .task {
            await viewModel.startSession()
        }
        .onDisappear {
            Task { @MainActor in
                await viewModel.endSession()
            }
        }
        .sheet(isPresented: $viewModel.showTrackSelectionSheet) {
            PlayerTrackSelectionSheet(playerManager: viewModel.playerManager)
        }
        .navigationBarBackButtonHidden(true)
        .statusBarHidden(true)
        .persistentSystemOverlays(viewModel.isControlsVisible ? .visible : .hidden)
    }
}

#Preview {
    PlayerView(movieId: MockData.dunePartTwo.id)
        .environment(NavigationRouter())
}
