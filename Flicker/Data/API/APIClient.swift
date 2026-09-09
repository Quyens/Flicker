import Foundation

/// Centralized networking interface for all Flicker remote requests (AGENTS.md Section 7).
public protocol APIClient: Sendable {
    /// Executes a typed endpoint request and decodes the response into Decodable model T.
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    
    /// Executes an endpoint request and returns raw Data and HTTPURLResponse.
    func requestRaw(_ endpoint: Endpoint) async throws -> (Data, HTTPURLResponse)
}

/// Standard production implementation of APIClient utilizing URLSession.
public final class DefaultAPIClient: APIClient, @unchecked Sendable {
    private let baseURL: URL
    private let session: URLSession
    private let defaultHeaders: [String: String]
    private let decoder: JSONDecoder
    
    public init(
        baseURL: URL,
        session: URLSession = .shared,
        defaultHeaders: [String: String] = [:],
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        self.session = session
        self.defaultHeaders = defaultHeaders
        self.decoder = decoder
        
        // Default decoder uses snake_case conversion for REST API compatibility
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    public func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let (data, response) = try await requestRaw(endpoint)
        
        do {
            let decoded = try decoder.decode(T.self, from: data)
            AppLogger.network.debug("Decoded response into \(String(describing: T.self)) successfully.")
            return decoded
        } catch let decodingError {
            AppLogger.network.error("Decoding error for \(endpoint.path): \(decodingError.localizedDescription)")
            throw NetworkError.decodingError(underlying: decodingError.localizedDescription)
        }
    }
    
    public func requestRaw(_ endpoint: Endpoint) async throws -> (Data, HTTPURLResponse) {
        let request: URLRequest
        do {
            request = try endpoint.makeURLRequest(baseURL: baseURL, defaultHeaders: defaultHeaders)
        } catch {
            throw error
        }
        
        let path = endpoint.path
        let method = endpoint.method.rawValue
        AppLogger.network.info("Sending request: [\(method)] \(path)")
        
        let data: Data
        let response: URLResponse
        
        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError {
            AppLogger.network.error("URLSession error for [\(method)] \(path): \(urlError.localizedDescription)")
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                throw NetworkError.noInternetConnection
            case .timedOut:
                throw NetworkError.timeout
            case .cancelled:
                throw NetworkError.cancelled
            default:
                throw NetworkError.networkFailure(underlying: urlError.localizedDescription)
            }
        } catch {
            AppLogger.network.error("Network error: \(error.localizedDescription)")
            throw NetworkError.networkFailure(underlying: error.localizedDescription)
        }
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.unknown
        }
        
        let statusCode = httpResponse.statusCode
        AppLogger.network.info("Received response: [\(statusCode)] for \(path) (\(data.count) bytes)")
        
        guard (200...299).contains(statusCode) else {
            if statusCode == 401 || statusCode == 403 {
                throw NetworkError.unauthorized
            }
            throw NetworkError.httpError(statusCode: statusCode, data: data)
        }
        
        return (data, httpResponse)
    }
}
