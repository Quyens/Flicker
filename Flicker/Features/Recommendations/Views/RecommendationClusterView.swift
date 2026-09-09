import SwiftUI

/// Horizontal cinematic row displaying a grouped recommendation cluster
public struct RecommendationClusterView: View {
    let cluster: RecommendationCluster
    let onSelectMovie: (Movie) -> Void
    
    public init(
        cluster: RecommendationCluster,
        onSelectMovie: @escaping (Movie) -> Void
    ) {
        self.cluster = cluster
        self.onSelectMovie = onSelectMovie
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            // Cluster Header
            HStack(alignment: .center, spacing: FlickerSpacing.xSmall) {
                Image(systemName: cluster.type.iconName)
                    .foregroundColor(FlickerColors.brandPrimary)
                    .font(.system(size: 16, weight: .semibold))
                
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: FlickerSpacing.xSmall) {
                        Text(cluster.title)
                            .font(FlickerTypography.titleMedium)
                            .foregroundColor(FlickerColors.textPrimary)
                        
                        if let badge = cluster.badge {
                            Text(badge)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(FlickerColors.brandPrimary)
                                .padding(.horizontal, FlickerSpacing.xxSmall)
                                .padding(.vertical, 2)
                                .background(FlickerColors.brandPrimary.opacity(0.15))
                                .cornerRadius(FlickerRadius.small)
                        }
                    }
                    
                    Text(cluster.subtitle)
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textSecondary)
                }
                
                Spacer()
            }
            .padding(.horizontal, FlickerSpacing.medium)
            
            // Horizontal Movie Scroll
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: FlickerSpacing.medium) {
                    ForEach(cluster.movies) { movie in
                        FlickerMovieCard(
                            title: movie.title,
                            posterURL: movie.posterURL,
                            rating: movie.rating > 0 ? movie.rating : nil,
                            releaseYear: movie.releaseYear,
                            genre: movie.genres.first?.name,
                            width: 140
                        ) {
                            onSelectMovie(movie)
                        }
                    }
                }
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.xxSmall)
            }
        }
    }
}
