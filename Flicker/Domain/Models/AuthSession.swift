import Foundation

/// Model representing an active user authentication session (ROADMAP Phase 10).
public struct AuthSession: Hashable, Sendable, Codable {
    public let user: User
    public let token: String
    public let createdAt: Date
    
    public init(
        user: User,
        token: String,
        createdAt: Date = Date()
    ) {
        self.user = user
        self.token = token
        self.createdAt = createdAt
    }
}
