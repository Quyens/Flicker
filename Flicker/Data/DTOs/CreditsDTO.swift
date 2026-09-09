import Foundation

/// Data Transfer Object representing cast member in credits payload.
public struct CastDTO: Codable, Sendable {
    public let id: Int
    public let name: String
    public let character: String?
    public let profilePath: String?
    public let order: Int?
    
    public init(
        id: Int,
        name: String,
        character: String? = nil,
        profilePath: String? = nil,
        order: Int? = nil
    ) {
        self.id = id
        self.name = name
        self.character = character
        self.profilePath = profilePath
        self.order = order
    }
}

/// Data Transfer Object representing crew member in credits payload.
public struct CrewDTO: Codable, Sendable {
    public let id: Int
    public let name: String
    public let job: String?
    public let department: String?
    public let profilePath: String?
    
    public init(
        id: Int,
        name: String,
        job: String? = nil,
        department: String? = nil,
        profilePath: String? = nil
    ) {
        self.id = id
        self.name = name
        self.job = job
        self.department = department
        self.profilePath = profilePath
    }
}

/// Data Transfer Object aggregating credits payload.
public struct CreditsDTO: Codable, Sendable {
    public let cast: [CastDTO]?
    public let crew: [CrewDTO]?
    
    public init(cast: [CastDTO]? = nil, crew: [CrewDTO]? = nil) {
        self.cast = cast
        self.crew = crew
    }
}
