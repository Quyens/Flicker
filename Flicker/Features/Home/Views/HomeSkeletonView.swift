import SwiftUI

/// Skeleton UI for the Home screen during initial loading (ROADMAP 3.6).
public struct HomeSkeletonView: View {
    public init() {}
    
    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: FlickerSpacing.xxLarge) {
                // 1. Hero Skeleton
                ZStack(alignment: .bottomLeading) {
                    FlickerSkeleton(.backdrop(height: 440))
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        HStack(spacing: FlickerSpacing.xSmall) {
                            FlickerSkeleton(.text(width: 70, height: 20))
                            FlickerSkeleton(.text(width: 45, height: 20))
                            FlickerSkeleton(.text(width: 60, height: 20))
                        }
                        FlickerSkeleton(.text(width: 240, height: 32))
                        FlickerSkeleton(.text(width: 320, height: 16))
                        FlickerSkeleton(.text(width: 280, height: 16))
                        
                        HStack(spacing: FlickerSpacing.medium) {
                            FlickerSkeleton(.text(width: 130, height: 44))
                            FlickerSkeleton(.text(width: 120, height: 44))
                        }
                        .padding(.top, FlickerSpacing.small)
                    }
                    .padding(FlickerSpacing.large)
                }
                
                // 2. Continue Watching Skeleton
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    FlickerSkeleton(.text(width: 160, height: 20))
                        .padding(.horizontal, FlickerSpacing.large)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: FlickerSpacing.medium) {
                            ForEach(0..<3) { _ in
                                VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                                    FlickerSkeleton(.poster(width: 220, height: 124))
                                    FlickerSkeleton(.text(width: 140, height: 14))
                                }
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                    }
                }
                
                // 3. Trending Skeleton Carousel
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    FlickerSkeleton(.text(width: 140, height: 20))
                        .padding(.horizontal, FlickerSpacing.large)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: FlickerSpacing.medium) {
                            ForEach(0..<4) { _ in
                                VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                                    FlickerSkeleton(.poster(width: 140, height: 210))
                                    FlickerSkeleton(.text(width: 120, height: 14))
                                    FlickerSkeleton(.text(width: 80, height: 12))
                                }
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                    }
                }
            }
            .padding(.bottom, FlickerSpacing.xxxLarge)
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        HomeSkeletonView()
    }
}
