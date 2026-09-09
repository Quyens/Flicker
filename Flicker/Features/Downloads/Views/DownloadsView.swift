import SwiftUI

/// Main Offline Library screen showcasing downloaded movies, download progress, and storage management.
public struct DownloadsView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel = DownloadsViewModel()
    
    public init() {}
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: FlickerSpacing.medium) {
                        switch viewModel.state {
                        case .idle, .loading:
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                                .frame(maxWidth: .infinity, minHeight: 200)
                            
                        case .loaded(let downloads, let storage):
                            // Storage Usage Header Bar
                            StorageUsageBarView(storage: storage)
                            
                            // Downloads List
                            LazyVStack(spacing: FlickerSpacing.small) {
                                ForEach(downloads) { item in
                                    DownloadItemRowView(
                                        item: item,
                                        onPlay: {
                                            router.navigate(to: .player(id: item.movieId))
                                        },
                                        onPause: {
                                            Task { await viewModel.pauseDownload(id: item.id) }
                                        },
                                        onResume: {
                                            Task { await viewModel.resumeDownload(id: item.id) }
                                        },
                                        onDelete: {
                                            Task { await viewModel.deleteDownload(id: item.id) }
                                        }
                                    )
                                }
                            }
                            
                        case .empty(let storage):
                            StorageUsageBarView(storage: storage)
                            
                            emptyLibraryView
                            
                        case .error(let message):
                            FlickerErrorView(message: message) {
                                Task { await viewModel.loadDownloads() }
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                    .padding(.top, FlickerSpacing.small)
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
                .refreshable {
                    await viewModel.loadDownloads()
                }
            }
        }
        .navigationTitle("Offline Downloads")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if case .loaded(let downloads, _) = viewModel.state, !downloads.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        viewModel.isDeleteAllAlertPresented = true
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 14))
                            .foregroundColor(FlickerColors.textTertiary)
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete All Downloads?",
            isPresented: $viewModel.isDeleteAllAlertPresented,
            titleVisibility: .visible
        ) {
            Button("Delete All Downloads", role: .destructive) {
                Task { await viewModel.deleteAllDownloads() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will purge all offline movie files and free up your device storage.")
        }
        .task {
            await viewModel.loadDownloads()
        }
    }
    
    // MARK: - Empty State
    
    private var emptyLibraryView: some View {
        VStack(spacing: FlickerSpacing.large) {
            ZStack {
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 80, height: 80)
                Image(systemName: "arrow.down.to.line.circle.fill")
                    .font(.system(size: 38))
                    .foregroundColor(FlickerColors.textTertiary)
            }
            .padding(.top, 40)
            
            VStack(spacing: 6) {
                Text("No Offline Downloads")
                    .font(FlickerTypography.titleMedium)
                    .foregroundColor(FlickerColors.textPrimary)
                Text("Download movies while connected to Wi-Fi to watch anywhere without using cellular data.")
                    .font(FlickerTypography.bodySmall)
                    .foregroundColor(FlickerColors.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, FlickerSpacing.large)
            }
            
            Button {
                router.navigate(to: .discovery())
            } label: {
                Text("Discover Movies to Download")
                    .font(FlickerTypography.bodySmall.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, FlickerSpacing.large)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, FlickerSpacing.small)
        }
    }
}
