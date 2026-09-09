import Foundation

/// Domain model representing a movie or television genre.
public struct Genre: Identifiable, Hashable, Sendable, Codable {
    public let id: Int
    public let name: String
    
    public init(id: Int, name: String) {
        self.id = id
        self.name = name
    }
}
