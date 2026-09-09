import Foundation

/// HTTP Methods supported by Flicker API client.
public enum HTTPMethod: String, Sendable {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

/// Protocol defining an HTTP endpoint abstraction.
public protocol Endpoint: Sendable {
    var path: String { get }
    var method: HTTPMethod { get }
    var queryParameters: [String: String]? { get }
    var headers: [String: String]? { get }
    var body: Data? { get }
}

public extension Endpoint {
    var method: HTTPMethod { .get }
    var queryParameters: [String: String]? { nil }
    var headers: [String: String]? { nil }
    var body: Data? { nil }
    
    /// Constructs a URLRequest from base URL and default headers.
    func makeURLRequest(baseURL: URL, defaultHeaders: [String: String]? = nil) throws -> URLRequest {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: true) else {
            throw NetworkError.invalidURL(path)
        }
        
        if let queryParameters, !queryParameters.isEmpty {
            components.queryItems = queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        
        guard let url = components.url else {
            throw NetworkError.invalidURL(path)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // Add default headers first
        if let defaultHeaders {
            for (key, value) in defaultHeaders {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        // Endpoint-specific headers override defaults
        if let headers {
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
        }
        
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        return request
    }
}

/// Endpoints scoped for Movies (Trending, Popular, Movie Detail, Search).
public enum MovieEndpoint: Endpoint {
    case trending(page: Int = 1)
    case popular(page: Int = 1)
    case detail(id: String)
    case search(query: String, page: Int = 1)
    
    public var path: String {
        switch self {
        case .trending:
            return "trending/movie/day"
        case .popular:
            return "movie/popular"
        case .detail(let id):
            return "movie/\(id)"
        case .search:
            return "search/movie"
        }
    }
    
    public var queryParameters: [String: String]? {
        switch self {
        case .trending(let page):
            return ["page": String(page)]
        case .popular(let page):
            return ["page": String(page)]
        case .detail:
            return ["append_to_response": "credits,videos"]
        case .search(let query, let page):
            return ["query": query, "page": String(page)]
        }
    }
}
