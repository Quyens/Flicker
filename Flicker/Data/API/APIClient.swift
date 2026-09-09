import Foundation

/// Centralized networking interface for all Flicker remote requests (AGENTS.md Section 7).
public protocol APIClient: Sendable {
    /// Executes a typed endpoint request and decodes the response into Decodable model T.
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
    
    /// Executes an endpoint request and returns raw Data and HTTPURLResponse.
    func requestRaw(_ endpoint: Endpoint) async throws -> (Data, HTTPURLResponse)
}

/// Actor managing concurrent in-flight HTTP requests to ensure thread safety without NSLock async warnings
private actor RequestDeduplicator {
    private var inFlightRequests: [String: Task<(Data, HTTPURLResponse), Error>] = [:]
    
    func getInFlight(for key: String) -> Task<(Data, HTTPURLResponse), Error>? {
        inFlightRequests[key]
    }
    
    func setInFlight(_ task: Task<(Data, HTTPURLResponse), Error>, for key: String) {
        inFlightRequests[key] = task
    }
    
    func removeInFlight(for key: String) {
        inFlightRequests.removeValue(forKey: key)
    }
}

/// Standard production implementation of APIClient utilizing URLSession with response caching and request deduplication (ROADMAP Phase 18).
public final class DefaultAPIClient: APIClient, @unchecked Sendable {
    private let baseURL: URL
    private let session: URLSession
    private let defaultHeaders: [String: String]
    private let decoder: JSONDecoder
    
    // Request Deduplication
    private let deduplicator = RequestDeduplicator()
    
    public init(
        baseURL: URL,
        session: URLSession? = nil,
        defaultHeaders: [String: String] = [:],
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.baseURL = baseURL
        
        // Configure standard session with optimized memory and disk caches (ROADMAP Phase 18)
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.urlCache = URLCache(
                memoryCapacity: 20 * 1024 * 1024, // 20 MB memory
                diskCapacity: 100 * 1024 * 1024,  // 100 MB disk
                diskPath: "FlickerAPICache"
            )
            config.requestCachePolicy = .useProtocolCachePolicy
            config.timeoutIntervalForRequest = 15.0
            config.timeoutIntervalForResource = 30.0
            self.session = URLSession(configuration: config)
        }
        
        self.defaultHeaders = defaultHeaders
        self.decoder = decoder
        
        // Default decoder uses snake_case conversion for REST API compatibility
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    public func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let (data, _) = try await requestRaw(endpoint)
        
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
        let requestKey = "\(endpoint.method.rawValue)_\(endpoint.path)_\(endpoint.queryParameters ?? [:])"
        
        // Deduplicate concurrent in-flight GET requests
        if endpoint.method == .get {
            if let ongoingTask = await deduplicator.getInFlight(for: requestKey) {
                AppLogger.network.debug("Deduplicating in-flight request: \(requestKey)")
                return try await ongoingTask.value
            }
        }
        
        let task = Task<(Data, HTTPURLResponse), Error> {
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
        
        if endpoint.method == .get {
            await deduplicator.setInFlight(task, for: requestKey)
        }
        
        defer {
            if endpoint.method == .get {
                Task {
                    await deduplicator.removeInFlight(for: requestKey)
                }
            }
        }
        
        return try await task.value
    }
}
