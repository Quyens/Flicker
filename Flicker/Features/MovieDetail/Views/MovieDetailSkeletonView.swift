import SwiftUI

/// Shimmer skeleton loading state for Movie Detail screen.
public struct MovieDetailSkeletonView: View {
    public init() {}
    
    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: FlickerSpacing.large) {
                // 1. Backdrop Skeleton
                FlickerSkeleton(.backdrop(height: 340))
                
                // 2. Poster and Title row
                HStack(alignment: .bottom, spacing: FlickerSpacing.large) {
                    FlickerSkeleton(.poster(width: 120, height: 180))
                        .offset(y: -40)
                        .padding(.bottom, -40)
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        FlickerSkeleton(.text(width: 180, height: 26))
                        FlickerSkeleton(.text(width: 120, height: 14))
                        HStack(spacing: FlickerSpacing.xSmall) {
                            FlickerSkeleton(.text(width: 40, height: 16))
                            FlickerSkeleton(.text(width: 50, height: 16))
                            FlickerSkeleton(.text(width: 40, height: 16))
                        }
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
                
                // 3. Action Buttons
                HStack(spacing: FlickerSpacing.medium) {
                    FlickerSkeleton(.text(width: 140, height: 48))
                    FlickerSkeleton(.text(width: 120, height: 48))
                }
                .padding(.horizontal, FlickerSpacing.large)
                
                // 4. Synopsis Lines
                VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                    FlickerSkeleton(.text(width: 100, height: 18))
                    FlickerSkeleton(.text(width: nil, height: 14))
                    FlickerSkeleton(.text(width: nil, height: 14))
                    FlickerSkeleton(.text(width: 260, height: 14))
                }
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.top, FlickerSpacing.small)
                
                // 5. Cast Avatars
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    FlickerSkeleton(.text(width: 90, height: 18))
                        .padding(.horizontal, FlickerSpacing.large)
                    
                    HStack(spacing: FlickerSpacing.large) {
                        ForEach(0..<4) { _ in
                            VStack(spacing: FlickerSpacing.xxSmall) {
                                FlickerSkeleton(.circle(size: 68))
                                FlickerSkeleton(.text(width: 60, height: 12))
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                }
            }
            .padding(.bottom, FlickerSpacing.xxxLarge)
        }
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        MovieDetailSkeletonView()
    }
}
