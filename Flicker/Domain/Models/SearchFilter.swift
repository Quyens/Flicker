import Foundation

/// Filter criteria for refining movie search results (ROADMAP Phase 7).
public struct SearchFilter: Equatable, Sendable {
    public var genreId: Int?
    public var minRating: Double?
    public var releaseYear: Int?
    
    public init(
        genreId: Int? = nil,
        minRating: Double? = nil,
        releaseYear: Int? = nil
    ) {
        self.genreId = genreId
        self.minRating = minRating
        self.releaseYear = releaseYear
    }
    
    /// Returns true if any filter criteria is active.
    public var isActive: Bool {
        genreId != nil || minRating != nil || releaseYear != nil
    }
    
    /// Resets all active filters.
    public mutating func reset() {
        genreId = nil
        minRating = nil
        releaseYear = nil
    }
    
    /// Available minimum rating filter presets.
    public static let ratingPresets: [Double] = [7.0, 8.0, 8.5]
    
    /// Common available release year filter options.
    public static let yearOptions: [Int] = [2024, 2023, 2022, 2021, 2020, 2019, 2010]
}
