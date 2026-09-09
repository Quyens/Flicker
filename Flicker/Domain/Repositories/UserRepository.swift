import Foundation

/// Repository protocol abstracting user authentication and session operations (AGENTS.md Section 5).
public protocol UserRepository: Sendable {
    /// Retrieves the currently authenticated user if an active session exists.
    func getCurrentUser() async throws -> User?
    
    /// Authenticates a user with email and password credentials.
    func login(email: String, password: String) async throws -> User
    
    /// Registers a new user account.
    func register(name: String, email: String, password: String) async throws -> User
    
    /// Terminates current user session.
    func logout() async throws
    
    /// Updates mutable profile properties.
    func updateProfile(name: String, avatarURL: URL?) async throws -> User
    
    /// Updates subscription tier.
    func updateSubscriptionPlan(plan: SubscriptionPlan) async throws -> User
}

/// Domain errors related to authentication and user account operations.
public enum AuthError: LocalizedError, Sendable {
    case invalidCredentials
    case emailAlreadyInUse
    case userNotFound
    case weakPassword
    case invalidEmailFormat
    
    public var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email address or password. Please try again."
        case .emailAlreadyInUse:
            return "An account with this email already exists."
        case .userNotFound:
            return "User account could not be found."
        case .weakPassword:
            return "Password must be at least 6 characters long."
        case .invalidEmailFormat:
            return "Please enter a valid email address."
        }
    }
}
