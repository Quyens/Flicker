import Foundation

/// Domain model representing a cast or crew member.
public struct Person: Identifiable, Hashable, Sendable, Codable {
    public enum Role: String, Hashable, Sendable, Codable {
        case actor
        case director
        case writer
        case producer
    }
    
    public let id: String
    public let name: String
    public let role: Role
    public let characterName: String?
    public let profileImageURL: URL?
    
    public init(
        id: String,
        name: String,
        role: Role = .actor,
        characterName: String? = nil,
        profileImageURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.characterName = characterName
        self.profileImageURL = profileImageURL
    }
}
