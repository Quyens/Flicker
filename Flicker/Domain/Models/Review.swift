import Foundation

/// Domain model representing a user rating and review for a cinematic title.
public struct Review: Identifiable, Hashable, Sendable, Codable {
    public let id: String
    public let movieId: String
    public let userId: String
    public let authorName: String
    public let authorAvatarURL: URL?
    public var rating: Double // 1.0 to 5.0
    public var title: String
    public var content: String
    public let createdAt: Date
    public var updatedAt: Date?
    public var likesCount: Int
    public var isLikedByCurrentUser: Bool
    public var containsSpoilers: Bool
    
    public init(
        id: String = UUID().uuidString,
        movieId: String,
        userId: String,
        authorName: String,
        authorAvatarURL: URL? = nil,
        rating: Double,
        title: String,
        content: String,
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        likesCount: Int = 0,
        isLikedByCurrentUser: Bool = false,
        containsSpoilers: Bool = false
    ) {
        self.id = id
        self.movieId = movieId
        self.userId = userId
        self.authorName = authorName
        self.authorAvatarURL = authorAvatarURL
        self.rating = rating
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.likesCount = likesCount
        self.isLikedByCurrentUser = isLikedByCurrentUser
        self.containsSpoilers = containsSpoilers
    }
    
    public var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: updatedAt ?? createdAt)
    }
}

/// Helper model computing rating distribution and summary.
public struct MovieRatingSummary: Sendable, Equatable {
    public let averageRating: Double
    public let totalReviewsCount: Int
    public let distribution: [Int: Double] // 1...5 stars mapped to ratio 0.0...1.0
    
    public init(reviews: [Review]) {
        self.totalReviewsCount = reviews.count
        guard !reviews.isEmpty else {
            self.averageRating = 0.0
            self.distribution = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
            return
        }
        
        let sum = reviews.reduce(0.0) { $0 + $1.rating }
        self.averageRating = sum / Double(reviews.count)
        
        var counts: [Int: Int] = [1: 0, 2: 0, 3: 0, 4: 0, 5: 0]
        for review in reviews {
            let star = min(5, max(1, Int(review.rating.rounded())))
            counts[star, default: 0] += 1
        }
        
        var dist: [Int: Double] = [:]
        for star in 1...5 {
            dist[star] = Double(counts[star, default: 0]) / Double(reviews.count)
        }
        self.distribution = dist
    }
}
