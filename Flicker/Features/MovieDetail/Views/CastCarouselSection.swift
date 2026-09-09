import SwiftUI

/// Section displaying movie cast and crew information with actor avatars and roles.
public struct CastCarouselSection: View {
    @Environment(NavigationRouter.self) private var router
    private let cast: [Person]
    private let directors: [Person]
    
    public init(cast: [Person], directors: [Person]) {
        self.cast = cast
        self.directors = directors
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            // Directors information
            if !directors.isEmpty {
                VStack(alignment: .leading, spacing: FlickerSpacing.xxSmall) {
                    Text("DIRECTOR")
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textTertiary)
                    
                    HStack(spacing: 8) {
                        ForEach(directors) { director in
                            Button {
                                router.navigate(to: .personDetail(person: director))
                            } label: {
                                Text(director.name)
                                    .font(FlickerTypography.bodyMedium.weight(.semibold))
                                    .foregroundStyle(FlickerColors.brandPrimary)
                                    .underline()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, FlickerSpacing.large)
            }
            
            // Cast list carousel
            if !cast.isEmpty {
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    FlickerSectionHeader(title: "Top Cast")
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: FlickerSpacing.large) {
                            ForEach(cast) { person in
                                Button {
                                    router.navigate(to: .personDetail(person: person))
                                } label: {
                                    castCard(person)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                    }
                }
            }
        }
    }
    
    @ViewBuilder
    private func castCard(_ person: Person) -> some View {
        VStack(spacing: FlickerSpacing.xxSmall) {
            // Circular profile avatar
            ZStack {
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 68, height: 68)
                
                if let profileURL = person.profileImageURL {
                    AsyncImage(url: profileURL) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 68, height: 68)
                                .clipped()
                        default:
                            personFallbackIcon
                        }
                    }
                } else {
                    personFallbackIcon
                }
            }
            .frame(width: 68, height: 68)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
            .flickerShadow(FlickerShadows.card)
            
            // Actor Name
            Text(person.name)
                .font(FlickerTypography.bodySmall.weight(.medium))
                .foregroundStyle(FlickerColors.textPrimary)
                .lineLimit(1)
                .frame(width: 80)
            
            // Character Name
            if let character = person.characterName {
                Text(character)
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textTertiary)
                    .lineLimit(1)
                    .frame(width: 80)
            }
        }
    }
    
    private var personFallbackIcon: some View {
        Image(systemName: "person.fill")
            .font(.system(size: 26))
            .foregroundStyle(FlickerColors.textTertiary)
    }
}

#Preview {
    ZStack {
        FlickerColors.backgroundPrimary.ignoresSafeArea()
        CastCarouselSection(
            cast: MockData.dunePartTwo.cast,
            directors: MockData.dunePartTwo.directors
        )
    }
}
