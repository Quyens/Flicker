import Foundation

/// Data Transfer Object representing genre metadata in API payloads.
public struct GenreDTO: Codable, Sendable {
    public let id: Int
    public let name: String
    
    public init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}
