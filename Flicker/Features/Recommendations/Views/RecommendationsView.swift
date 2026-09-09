import SwiftUI

/// Main Recommendations screen providing personalized clusters and smart mood search
public struct RecommendationsView: View {
    @State private var viewModel = RecommendationsViewModel()
    @Environment(\.dismiss) private var dismiss
    
    private let router = AppContainer.shared.router
    
    public init() {}
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header Bar
                headerBar
                
                // Smart Search & Chips Bar
                SmartQueryBarView(
                    queryText: $viewModel.queryText,
                    quickPrompts: viewModel.quickPrompts,
                    onSearch: { query in
                        Task {
                            await viewModel.performSmartQuery(query)
                        }
                    },
                    onClear: {
                        Task {
                            await viewModel.clearQuery()
                        }
                    }
                )
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.small)
                
                // Content Switcher
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: FlickerSpacing.large) {
                        switch viewModel.state {
                        case .idle, .loading:
                            FlickerLoadingView(message: "Đang phân tích gu điện ảnh của bạn...")
                                .padding(.top, 60)
                            
                        case .loaded(let clusters, let affinities):
                            // User Affinities Banner
                            if affinities.totalItemsAnalyzed > 0 {
                                affinitiesBanner(affinities: affinities)
                            }
                            
                            // Clusters
                            ForEach(clusters) { cluster in
                                RecommendationClusterView(cluster: cluster) { movie in
                                    router.navigate(to: .movieDetail(id: movie.id))
                                }
                            }
                            
                        case .queryResults(let query, let movies):
                            queryResultsSection(query: query, movies: movies)
                            
                        case .empty:
                            FlickerEmptyState(
                                icon: "sparkles",
                                title: "Chưa Đủ Dữ Liệu Gợi Ý",
                                message: "Hãy xem phim hoặc thêm các tác phẩm bạn yêu thích vào Watchlist để Flicker hiểu gu của bạn hơn nhé!",
                                actionTitle: "Khám Phá Phim Hay"
                            ) {
                                router.navigate(to: .home)
                            }
                            .padding(.top, 60)
                            
                        case .error(let message):
                            FlickerErrorView(
                                message: message,
                                retryAction: {
                                    Task {
                                        await viewModel.loadRecommendations()
                                    }
                                }
                            )
                            .padding(.top, 60)
                        }
                    }
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
            }
        }
        .task {
            if case .idle = viewModel.state {
                await viewModel.loadRecommendations()
            }
        }
    }
    
    // MARK: - Header Bar
    private var headerBar: some View {
        HStack(spacing: FlickerSpacing.small) {
            Button(action: {
                if router.path.isEmpty {
                    dismiss()
                } else {
                    router.pop()
                }
            }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(FlickerColors.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("Gợi Ý Dành Cho Bạn")
                        .font(FlickerTypography.titleLarge)
                        .foregroundColor(FlickerColors.textPrimary)
                    
                    Image(systemName: "sparkles")
                        .font(.system(size: 16))
                        .foregroundColor(FlickerColors.brandPrimary)
                }
                
                Text("May đo theo sở thích và gu điện ảnh riêng của bạn")
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.textSecondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, FlickerSpacing.medium)
        .padding(.top, FlickerSpacing.small)
        .padding(.bottom, FlickerSpacing.xSmall)
    }
    
    // MARK: - Affinities Banner
    private func affinitiesBanner(affinities: UserAffinities) -> some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
            HStack(spacing: FlickerSpacing.xSmall) {
                Image(systemName: "waveform.path.ecg")
                    .foregroundColor(FlickerColors.brandPrimary)
                    .font(.system(size: 13, weight: .bold))
                
                Text("HỒ SƠ GU ĐIỆN ẢNH")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(FlickerColors.brandPrimary)
                
                Spacer()
                
                Text("\(affinities.totalItemsAnalyzed) tác phẩm phân tích")
                    .font(.system(size: 11))
                    .foregroundColor(FlickerColors.textTertiary)
            }
            
            HStack(spacing: FlickerSpacing.small) {
                if !affinities.favoriteGenres.isEmpty {
                    Text("Thể loại:")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textTertiary)
                    
                    Text(affinities.favoriteGenres.prefix(3).map { $0.name }.joined(separator: ", "))
                        .font(FlickerTypography.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(FlickerColors.textPrimary)
                }
            }
            
            if !affinities.favoriteActors.isEmpty {
                HStack(spacing: FlickerSpacing.small) {
                    Text("Diễn viên quen thuộc:")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textTertiary)
                    
                    Text(affinities.favoriteActors.prefix(3).joined(separator: ", "))
                        .font(FlickerTypography.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(FlickerColors.textSecondary)
                }
            }
        }
        .padding(FlickerSpacing.small)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FlickerColors.surfaceCard.opacity(0.6))
        .cornerRadius(FlickerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        .padding(.horizontal, FlickerSpacing.medium)
    }
    
    // MARK: - Query Results Section
    private func queryResultsSection(query: String, movies: [Movie]) -> some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Kết quả thông minh")
                        .font(FlickerTypography.titleMedium)
                        .foregroundColor(FlickerColors.textPrimary)
                    
                    Text("Phù hợp với yêu cầu: \"\(query)\"")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textSecondary)
                }
                
                Spacer()
                
                Text("\(movies.count) phim")
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.brandPrimary)
                    .padding(.horizontal, FlickerSpacing.small)
                    .padding(.vertical, 2)
                    .background(FlickerColors.brandPrimary.opacity(0.15))
                    .cornerRadius(FlickerRadius.small)
            }
            .padding(.horizontal, FlickerSpacing.medium)
            
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: FlickerSpacing.small),
                    GridItem(.flexible(), spacing: FlickerSpacing.small)
                ],
                spacing: FlickerSpacing.medium
            ) {
                ForEach(movies) { movie in
                    FlickerMovieCard(
                        title: movie.title,
                        posterURL: movie.posterURL,
                        rating: movie.rating > 0 ? movie.rating : nil,
                        releaseYear: movie.releaseYear,
                        genre: movie.genres.first?.name,
                        width: 160
                    ) {
                        router.navigate(to: .movieDetail(id: movie.id))
                    }
                }
            }
            .padding(.horizontal, FlickerSpacing.medium)
        }
    }
}
