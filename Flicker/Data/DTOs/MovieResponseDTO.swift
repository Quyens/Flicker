import Foundation

/// Paginated API response structure for movie list endpoints.
public struct MovieResponseDTO: Codable, Sendable {
    public let page: Int
    public let results: [MovieDTO]
    public let totalPages: Int?
    public let totalResults: Int?
    
    public init(
        page: Int,
        results: [MovieDTO],
        totalPages: Int? = nil,
        totalResults: Int? = nil
    ) {
        self.page = page
        self.results = results
        self.totalPages = totalPages
        self.totalResults = totalResults
    }
}
