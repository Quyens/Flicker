import SwiftUI
import Observation

/// ViewModel managing user login, registration, validation, and demo credential autofill (ROADMAP Phase 10).
@Observable
@MainActor
public final class AuthViewModel {
    public var name: String = ""
    public var email: String = ""
    public var password: String = ""
    public var confirmPassword: String = ""
    public var isPasswordVisible: Bool = false
    public private(set) var state: AuthState = .idle
    
    private let loginUseCase: LoginUseCase
    private let registerUseCase: RegisterUseCase
    
    public init(
        loginUseCase: LoginUseCase? = nil,
        registerUseCase: RegisterUseCase? = nil
    ) {
        let repo = AppContainer.shared.userRepository
        self.loginUseCase = loginUseCase ?? DefaultLoginUseCase(userRepository: repo)
        self.registerUseCase = registerUseCase ?? DefaultRegisterUseCase(userRepository: repo)
    }
    
    /// Pre-populates the fields with the pre-seeded VIP demo account for effortless testing.
    public func fillDemoCredentials() {
        self.email = "alex.flicker@cinematic.io"
        self.password = "Password123!"
        self.state = .idle
    }
    
    /// Authenticates with provided email and password.
    public func login() async {
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedEmail.isEmpty else {
            self.state = .error(message: "Please enter your email address.")
            return
        }
        guard !password.isEmpty else {
            self.state = .error(message: "Please enter your password.")
            return
        }
        
        self.state = .submitting
        
        do {
            let user = try await loginUseCase.execute(email: trimmedEmail, password: password)
            self.state = .authenticated(user)
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            self.state = .error(message: message)
        }
    }
    
    /// Registers a new user account.
    public func register() async {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            self.state = .error(message: "Please enter your full name.")
            return
        }
        guard !trimmedEmail.isEmpty else {
            self.state = .error(message: "Please enter your email address.")
            return
        }
        guard password.count >= 6 else {
            self.state = .error(message: "Password must be at least 6 characters.")
            return
        }
        guard password == confirmPassword else {
            self.state = .error(message: "Passwords do not match.")
            return
        }
        
        self.state = .submitting
        
        do {
            let user = try await registerUseCase.execute(name: trimmedName, email: trimmedEmail, password: password)
            self.state = .authenticated(user)
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            self.state = .error(message: message)
        }
    }
    
    public func clearError() {
        if case .error = state {
            self.state = .idle
        }
    }
}
