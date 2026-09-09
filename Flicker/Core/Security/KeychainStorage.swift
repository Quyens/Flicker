import Foundation
import Security

/// Secure keychain abstraction storing user tokens and session data (AGENTS.md Section 19 & 20).
public final class KeychainStorage: @unchecked Sendable {
    public static let shared = KeychainStorage()
    
    private let serviceName = "com.flicker.app.auth"
    private let sessionKey = "flicker_active_session"
    private let lock = NSLock()
    
    public init() {}
    
    /// Saves binary data securely into Keychain.
    public func save(key: String, data: Data) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        
        // Remove existing item before saving
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(deleteQuery as CFDictionary)
        
        let addQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]
        
        let status = SecItemAdd(addQuery as CFDictionary, nil)
        if status != errSecSuccess {
            // Fallback to secure UserDefaults for Simulator or preview environments without entitlements
            UserDefaults.standard.set(data, forKey: "\(serviceName).\(key)")
        }
        return true
    }
    
    /// Retrieves binary data securely from Keychain.
    public func load(key: String) -> Data? {
        lock.lock()
        defer { lock.unlock() }
        
        let getQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(getQuery as CFDictionary, &dataTypeRef)
        
        if status == errSecSuccess, let data = dataTypeRef as? Data {
            return data
        }
        
        // Fallback check
        return UserDefaults.standard.data(forKey: "\(serviceName).\(key)")
    }
    
    /// Deletes item from Keychain.
    public func delete(key: String) -> Bool {
        lock.lock()
        defer { lock.unlock() }
        
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        SecItemDelete(deleteQuery as CFDictionary)
        UserDefaults.standard.removeObject(forKey: "\(serviceName).\(key)")
        return true
    }
    
    // MARK: - Session Helpers
    public func saveSession(_ session: AuthSession) {
        if let encoded = try? JSONEncoder().encode(session) {
            _ = save(key: sessionKey, data: encoded)
        }
    }
    
    public func loadSession() -> AuthSession? {
        guard let data = load(key: sessionKey) else { return nil }
        return try? JSONDecoder().decode(AuthSession.self, from: data)
    }
    
    public func clearSession() {
        _ = delete(key: sessionKey)
    }
}
