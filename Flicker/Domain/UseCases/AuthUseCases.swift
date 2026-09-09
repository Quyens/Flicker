import Foundation

/// Use case authenticating user credentials (AGENTS.md Section 4 & 5).
public protocol LoginUseCase: Sendable {
    func execute(email: String, password: String) async throws -> User
}

public final class DefaultLoginUseCase: LoginUseCase, Sendable {
    private let userRepository: UserRepository
    
    public init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    public func execute(email: String, password: String) async throws -> User {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard trimmedEmail.contains("@") && trimmedEmail.contains(".") else {
            throw AuthError.invalidEmailFormat
        }
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        return try await userRepository.login(email: trimmedEmail, password: password)
    }
}

/// Use case creating a new user account (AGENTS.md Section 4 & 5).
public protocol RegisterUseCase: Sendable {
    func execute(name: String, email: String, password: String) async throws -> User
}

public final class DefaultRegisterUseCase: RegisterUseCase, Sendable {
    private let userRepository: UserRepository
    
    public init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    public func execute(name: String, email: String, password: String) async throws -> User {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard !trimmedName.isEmpty else {
            throw AuthError.invalidCredentials
        }
        guard trimmedEmail.contains("@") && trimmedEmail.contains(".") else {
            throw AuthError.invalidEmailFormat
        }
        guard password.count >= 6 else {
            throw AuthError.weakPassword
        }
        return try await userRepository.register(name: trimmedName, email: trimmedEmail, password: password)
    }
}

/// Use case terminating user session (AGENTS.md Section 4 & 5).
public protocol LogoutUseCase: Sendable {
    func execute() async throws
}

public final class DefaultLogoutUseCase: LogoutUseCase, Sendable {
    private let userRepository: UserRepository
    
    public init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    public func execute() async throws {
        try await userRepository.logout()
    }
}

/// Use case retrieving current user session (AGENTS.md Section 4 & 5).
public protocol GetCurrentUserUseCase: Sendable {
    func execute() async throws -> User?
}

public final class DefaultGetCurrentUserUseCase: GetCurrentUserUseCase, Sendable {
    private let userRepository: UserRepository
    
    public init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    public func execute() async throws -> User? {
        try await userRepository.getCurrentUser()
    }
}

/// Use case updating profile details (AGENTS.md Section 4 & 5).
public protocol UpdateProfileUseCase: Sendable {
    func execute(name: String, avatarURL: URL?) async throws -> User
}

public final class DefaultUpdateProfileUseCase: UpdateProfileUseCase, Sendable {
    private let userRepository: UserRepository
    
    public init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }
    
    public func execute(name: String, avatarURL: URL?) async throws -> User {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return try await userRepository.updateProfile(name: trimmedName, avatarURL: avatarURL)
    }
}
