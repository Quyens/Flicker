import Foundation

/// Primary category tabs for the discovery screen.
public enum DiscoveryCategory: String, CaseIterable, Identifiable, Sendable, Hashable {
    case all = "All"
    case topRated = "Top Rated"
    case newReleases = "New Releases"
    case comingSoon = "Coming Soon"
    case trending = "Trending"
    
    public var id: String { rawValue }
    
    public var iconName: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .topRated: return "star.fill"
        case .newReleases: return "sparkles"
        case .comingSoon: return "calendar.badge.clock"
        case .trending: return "flame.fill"
        }
    }
}

/// Sorting choices available in discovery advanced filter.
public enum DiscoverySortOption: String, CaseIterable, Identifiable, Sendable, Hashable {
    case popular = "Most Popular"
    case highestRated = "Highest Rated"
    case newest = "Newest First"
    case titleAZ = "Title (A-Z)"
    
    public var id: String { rawValue }
}

/// Structured filter criteria for movie discovery.
public struct DiscoveryFilter: Equatable, Sendable, Hashable {
    public var category: DiscoveryCategory
    public var genre: Genre?
    public var country: String?
    public var year: String?
    public var sortOption: DiscoverySortOption
    
    public init(
        category: DiscoveryCategory = .all,
        genre: Genre? = nil,
        country: String? = nil,
        year: String? = nil,
        sortOption: DiscoverySortOption = .popular
    ) {
        self.category = category
        self.genre = genre
        self.country = country
        self.year = year
        self.sortOption = sortOption
    }
    
    public var isDefault: Bool {
        category == .all &&
        genre == nil &&
        country == nil &&
        year == nil &&
        sortOption == .popular
    }
    
    public var activeFilterCount: Int {
        var count = 0
        if genre != nil { count += 1 }
        if country != nil { count += 1 }
        if year != nil { count += 1 }
        if sortOption != .popular { count += 1 }
        return count
    }
    
    public mutating func reset() {
        self = DiscoveryFilter(category: category)
    }
    
    // Curated discovery helper lists
    public static let availableCountries: [String] = [
        "United States",
        "United Kingdom",
        "South Korea",
        "Japan",
        "Vietnam",
        "France",
        "Germany"
    ]
    
    public static let availableYears: [String] = [
        "2026",
        "2025",
        "2024",
        "2023",
        "2022",
        "2021",
        "2020",
        "2019",
        "2014",
        "2010",
        "2008"
    ]
}
