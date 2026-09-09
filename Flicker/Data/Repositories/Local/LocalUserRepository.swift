import Foundation

/// Local and mock-backed implementation of UserRepository managing user sessions and accounts (ROADMAP Phase 10).
public actor LocalUserRepository: UserRepository {
    private let keychainStorage: KeychainStorage
    private var registeredUsers: [String: (user: User, passwordHash: String)] = [:]
    private var activeSession: AuthSession?
    
    public init(keychainStorage: KeychainStorage = .shared) {
        self.keychainStorage = keychainStorage
        
        // Pre-seed realistic Demo User account for immediate testing
        let demoUser = User(
            id: "user_demo_01",
            name: "Alex Rivera",
            email: "alex.flicker@cinematic.io",
            avatarURL: URL(string: "https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=300"),
            subscriptionPlan: .premium,
            joinedDate: Date().addingTimeInterval(-86400 * 180) // 6 months ago
        )
        registeredUsers[demoUser.email] = (demoUser, "Password123!")
        
        // Restore session from keychain
        if let savedSession = keychainStorage.loadSession() {
            self.activeSession = savedSession
            self.registeredUsers[savedSession.user.email] = (savedSession.user, "Password123!")
        } else {
            // Default to logged-in demo user on fresh launch for seamless streaming testing
            let session = AuthSession(user: demoUser, token: "demo_jwt_token_\(UUID().uuidString)")
            self.activeSession = session
            keychainStorage.saveSession(session)
        }
    }
    
    public func getCurrentUser() async throws -> User? {
        activeSession?.user
    }
    
    public func login(email: String, password: String) async throws -> User {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard let record = registeredUsers[normalizedEmail] else {
            throw AuthError.invalidCredentials
        }
        
        guard record.passwordHash == password else {
            throw AuthError.invalidCredentials
        }
        
        let session = AuthSession(user: record.user, token: "jwt_token_\(UUID().uuidString)")
        self.activeSession = session
        keychainStorage.saveSession(session)
        
        AppLogger.general.info("User '\(record.user.name)' logged in successfully.")
        return record.user
    }
    
    public func register(name: String, email: String, password: String) async throws -> User {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if registeredUsers[normalizedEmail] != nil {
            throw AuthError.emailAlreadyInUse
        }
        
        let newUser = User(
            id: "user_\(UUID().uuidString.prefix(8))",
            name: name,
            email: normalizedEmail,
            avatarURL: nil,
            subscriptionPlan: .free,
            joinedDate: Date()
        )
        
        registeredUsers[normalizedEmail] = (newUser, password)
        
        let session = AuthSession(user: newUser, token: "jwt_token_\(UUID().uuidString)")
        self.activeSession = session
        keychainStorage.saveSession(session)
        
        AppLogger.general.info("New user account created for '\(name)'.")
        return newUser
    }
    
    public func logout() async throws {
        self.activeSession = nil
        keychainStorage.clearSession()
        AppLogger.general.info("User session terminated.")
    }
    
    public func updateProfile(name: String, avatarURL: URL?) async throws -> User {
        guard var currentUser = activeSession?.user else {
            throw AuthError.userNotFound
        }
        
        currentUser.name = name
        currentUser.avatarURL = avatarURL
        
        if let record = registeredUsers[currentUser.email] {
            registeredUsers[currentUser.email] = (currentUser, record.passwordHash)
        }
        
        let updatedSession = AuthSession(user: currentUser, token: activeSession?.token ?? "")
        self.activeSession = updatedSession
        keychainStorage.saveSession(updatedSession)
        
        return currentUser
    }
    
    public func updateSubscriptionPlan(plan: SubscriptionPlan) async throws -> User {
        guard var currentUser = activeSession?.user else {
            throw AuthError.userNotFound
        }
        
        currentUser.subscriptionPlan = plan
        
        if let record = registeredUsers[currentUser.email] {
            registeredUsers[currentUser.email] = (currentUser, record.passwordHash)
        }
        
        let updatedSession = AuthSession(user: currentUser, token: activeSession?.token ?? "")
        self.activeSession = updatedSession
        keychainStorage.saveSession(updatedSession)
        
        return currentUser
    }
}
