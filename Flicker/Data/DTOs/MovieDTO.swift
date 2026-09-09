import Foundation

/// Data Transfer Object representing a movie in API payloads.
public struct MovieDTO: Codable, Sendable {
    public let id: Int
    public let title: String
    public let overview: String?
    public let posterPath: String?
    public let backdropPath: String?
    public let voteAverage: Double?
    public let voteCount: Int?
    public let releaseDate: String?
    public let genreIds: [Int]?
    public let genres: [GenreDTO]?
    public let runtime: Int?
    public let credits: CreditsDTO?
    
    public init(
        id: Int,
        title: String,
        overview: String? = nil,
        posterPath: String? = nil,
        backdropPath: String? = nil,
        voteAverage: Double? = nil,
        voteCount: Int? = nil,
        releaseDate: String? = nil,
        genreIds: [Int]? = nil,
        genres: [GenreDTO]? = nil,
        runtime: Int? = nil,
        credits: CreditsDTO? = nil
    ) {
        self.id = id
        self.title = title
        self.overview = overview
        self.posterPath = posterPath
        self.backdropPath = backdropPath
        self.voteAverage = voteAverage
        self.voteCount = voteCount
        self.releaseDate = releaseDate
        self.genreIds = genreIds
        self.genres = genres
        self.runtime = runtime
        self.credits = credits
    }
}
