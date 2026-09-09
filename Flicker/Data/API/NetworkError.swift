import Foundation

/// Centralized network error classification (AGENTS.md Section 7 & 16).
public enum NetworkError: LocalizedError, Sendable {
    case invalidURL(String)
    case httpError(statusCode: Int, data: Data?)
    case decodingError(underlying: String)
    case networkFailure(underlying: String)
    case noInternetConnection
    case timeout
    case cancelled
    case unauthorized
    case serverUnavailable
    case unknown
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL(let url):
            return "The request URL '\(url)' is invalid."
            
        case .httpError(let statusCode, _):
            switch statusCode {
            case 400:
                return "The server could not understand the request."
            case 401:
                return "Unauthorized access. Please check your credentials."
            case 403:
                return "Access forbidden to this resource."
            case 404:
                return "The requested movie or resource was not found."
            case 429:
                return "Too many requests. Please wait a moment before trying again."
            case 500...599:
                return "Movie service is currently unavailable. Please try again later."
            default:
                return "Received unexpected response from server (Code \(statusCode))."
            }
            
        case .decodingError:
            return "Unable to parse movie metadata. Please ensure the app is updated."
            
        case .networkFailure:
            return "A network error occurred while reaching the movie service. Please check your connection."
            
        case .noInternetConnection:
            return "No internet connection detected. Please verify your Wi-Fi or cellular data."
            
        case .timeout:
            return "The request timed out. The server took too long to respond."
            
        case .cancelled:
            return "The request was cancelled."
            
        case .unauthorized:
            return "Your session or API key is unauthorized."
            
        case .serverUnavailable:
            return "The movie server is temporarily down for maintenance."
            
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }
}
