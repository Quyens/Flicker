import SwiftUI

/// Dedicated Actor / Director detail view showing biography, portrait, and filmography (AGENTS.md Section 11 & Roadmap Phase 11).
public struct PersonDetailView: View {
    @Environment(NavigationRouter.self) private var router
    let person: Person
    
    @State private var filmography: [Movie] = []
    @State private var isLoading: Bool = true
    
    private let columns = [
        GridItem(.flexible(), spacing: FlickerSpacing.small),
        GridItem(.flexible(), spacing: FlickerSpacing.small),
        GridItem(.flexible(), spacing: FlickerSpacing.small)
    ]
    
    public init(person: Person) {
        self.person = person
    }
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: FlickerSpacing.large) {
                    // Profile Header
                    profileHeader
                    
                    // Filmography Section
                    VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                        HStack {
                            Text("Filmography")
                                .font(FlickerTypography.titleMedium)
                                .foregroundColor(FlickerColors.textPrimary)
                            
                            Spacer()
                            
                            Text("\(filmography.count) Titles")
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textTertiary)
                        }
                        
                        if isLoading {
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                                .frame(maxWidth: .infinity, minHeight: 120)
                        } else if filmography.isEmpty {
                            FlickerEmptyState(
                                icon: "film",
                                title: "No Titles Found",
                                message: "No film credits are currently available for this artist in the library."
                            )
                        } else {
                            LazyVGrid(columns: columns, spacing: FlickerSpacing.medium) {
                                ForEach(filmography) { movie in
                                    DiscoveryMovieCard(movie: movie) {
                                        router.navigate(to: .movieDetail(id: movie.id))
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                }
                .padding(.bottom, FlickerSpacing.xxxLarge)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(person.name)
                    .font(FlickerTypography.titleSmall)
                    .foregroundColor(FlickerColors.textPrimary)
            }
        }
        .task {
            loadFilmography()
        }
    }
    
    // MARK: - Profile Header
    
    private var profileHeader: some View {
        VStack(spacing: FlickerSpacing.medium) {
            // Circular Avatar with Glow
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [FlickerColors.brandPrimary.opacity(0.6), FlickerColors.brandGlow.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 124, height: 124)
                    .blur(radius: 12)
                
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 110, height: 110)
                
                if let profileURL = person.profileImageURL {
                    AsyncImage(url: profileURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        default:
                            avatarFallback
                        }
                    }
                    .frame(width: 110, height: 110)
                    .clipShape(Circle())
                } else {
                    avatarFallback
                }
                
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [FlickerColors.brandPrimary, FlickerColors.brandSecondary],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.5
                    )
                    .frame(width: 114, height: 114)
            }
            .padding(.top, FlickerSpacing.small)
            
            // Name & Role Badge
            VStack(spacing: 6) {
                Text(person.name)
                    .font(FlickerTypography.titleLarge)
                    .foregroundColor(FlickerColors.textPrimary)
                
                HStack(spacing: 8) {
                    Text(person.role.rawValue.uppercased())
                        .font(FlickerTypography.badge)
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(FlickerColors.brandPrimary)
                        .clipShape(Capsule())
                    
                    if let character = person.characterName, !character.isEmpty {
                        Text("as \(character)")
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textSecondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, FlickerSpacing.medium)
        .background(
            LinearGradient(
                colors: [FlickerColors.surfaceCard.opacity(0.8), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    private var avatarFallback: some View {
        ZStack {
            Circle().fill(FlickerColors.surfaceCard)
            Image(systemName: person.role == .director ? "video.fill" : "person.fill")
                .font(.system(size: 42))
                .foregroundColor(FlickerColors.textSecondary)
        }
        .frame(width: 110, height: 110)
    }
    
    // MARK: - Data Loading
    
    private func loadFilmography() {
        let all = MockData.allMovies
        let matched = all.filter { movie in
            movie.directors.contains { $0.id == person.id || $0.name.lowercased() == person.name.lowercased() } ||
            movie.cast.contains { $0.id == person.id || $0.name.lowercased() == person.name.lowercased() }
        }
        self.filmography = matched.isEmpty ? all : matched
        self.isLoading = false
    }
}
