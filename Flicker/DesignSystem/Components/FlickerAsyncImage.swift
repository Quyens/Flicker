import SwiftUI

/// High-performance asynchronous image view with two-tier caching (Memory -> Disk -> Network) and lifecycle cancellation (AGENTS.md Section 12).
public struct FlickerAsyncImage<Placeholder: View, Failure: View>: View {
    private let url: URL?
    private let contentMode: ContentMode
    private let placeholder: () -> Placeholder
    private let failure: () -> Failure
    
    @State private var loadedImage: UIImage?
    @State private var isLoading: Bool = false
    @State private var isFailed: Bool = false
    @State private var loadTask: Task<Void, Never>?
    
    public init(
        url: URL?,
        contentMode: ContentMode = .fill,
        @ViewBuilder placeholder: @escaping () -> Placeholder,
        @ViewBuilder failure: @escaping () -> Failure
    ) {
        self.url = url
        self.contentMode = contentMode
        self.placeholder = placeholder
        self.failure = failure
    }
    
    public var body: some View {
        ZStack {
            if let image = loadedImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .transition(.opacity.animation(.easeInOut(duration: 0.2)))
            } else if isFailed {
                failure()
            } else {
                placeholder()
            }
        }
        .task(id: url) {
            await fetchImage()
        }
        .onDisappear {
            loadTask?.cancel()
            loadTask = nil
        }
    }
    
    private func fetchImage() async {
        guard let url else {
            isFailed = true
            return
        }
        
        isLoading = true
        isFailed = false
        
        do {
            let image = try await ImageCacheManager.shared.loadImage(from: url)
            if !Task.isCancelled {
                self.loadedImage = image
                self.isLoading = false
            }
        } catch {
            if !Task.isCancelled {
                self.isFailed = true
                self.isLoading = false
            }
        }
    }
}
