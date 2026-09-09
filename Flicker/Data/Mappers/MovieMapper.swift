import Foundation

/// Pure mapper converting API DTOs into Domain Models (AGENTS.md Section 6).
public enum MovieMapper {
    public static let defaultPosterBaseURL = "https://image.tmdb.org/t/p/w500"
    public static let defaultBackdropBaseURL = "https://image.tmdb.org/t/p/w1280"
    public static let defaultProfileBaseURL = "https://image.tmdb.org/t/p/w185"
    
    /// Maps a MovieDTO to a Domain Movie entity.
    public static func toDomain(
        dto: MovieDTO,
        posterBaseURL: String = defaultPosterBaseURL,
        backdropBaseURL: String = defaultBackdropBaseURL,
        profileBaseURL: String = defaultProfileBaseURL
    ) -> Movie {
        // Construct safe image URLs
        let posterURL: URL? = {
            guard let path = dto.posterPath, !path.isEmpty else { return nil }
            return URL(string: "\(posterBaseURL)\(path)")
        }()
        
        let backdropURL: URL? = {
            guard let path = dto.backdropPath, !path.isEmpty else { return nil }
            return URL(string: "\(backdropBaseURL)\(path)")
        }()
        
        // Extract release year
        let releaseYear: String = {
            guard let releaseDate = dto.releaseDate, !releaseDate.isEmpty else {
                return "Unknown"
            }
            return String(releaseDate.prefix(4))
        }()
        
        // Map genres
        let genres: [Genre] = (dto.genres ?? []).map { genreDTO in
            Genre(id: genreDTO.id, name: genreDTO.name)
        }
        
        // Map cast members
        let cast: [Person] = (dto.credits?.cast ?? []).prefix(10).map { castDTO in
            let profileURL: URL? = {
                guard let path = castDTO.profilePath, !path.isEmpty else { return nil }
                return URL(string: "\(profileBaseURL)\(path)")
            }()
            return Person(
                id: String(castDTO.id),
                name: castDTO.name,
                role: .actor,
                characterName: castDTO.character,
                profileImageURL: profileURL
            )
        }
        
        // Map directors from crew
        let directors: [Person] = (dto.credits?.crew ?? []).filter { crewDTO in
            crewDTO.job?.lowercased() == "director"
        }.map { dirDTO in
            let profileURL: URL? = {
                guard let path = dirDTO.profilePath, !path.isEmpty else { return nil }
                return URL(string: "\(profileBaseURL)\(path)")
            }()
            return Person(
                id: String(dirDTO.id),
                name: dirDTO.name,
                role: .director,
                profileImageURL: profileURL
            )
        }
        
        return Movie(
            id: String(dto.id),
            title: dto.title,
            overview: dto.overview ?? "",
            posterURL: posterURL,
            backdropURL: backdropURL,
            rating: dto.voteAverage ?? 0.0,
            voteCount: dto.voteCount ?? 0,
            releaseYear: releaseYear,
            releaseDate: dto.releaseDate,
            runtimeMinutes: dto.runtime,
            genres: genres,
            cast: cast,
            directors: directors,
            isFeatured: false
        )
    }
}
