import Foundation
import Network

// MARK: - Skyport Data Validator

class SkyportDataValidator: ObservableObject {
    static let shared = SkyportDataValidator()

    @Published var isValidationInProgress: Bool = false
    @Published var lastValidationResult: ValidationResult?

    enum ValidationResult: Equatable {
        case success
        case networkError
        case invalidData
        case securityViolation
        case serverError(String)

        var description: String {
            switch self {
            case .success: return "Validation successful"
            case .networkError: return "Network connectivity issue"
            case .invalidData: return "Invalid data structure or values"
            case .securityViolation: return "A security violation was detected"
            case .serverError(let msg): return "Server error: \(msg)"
            }
        }
    }

    private let networkMonitor = NWPathMonitor()
    private let monitorQueue = DispatchQueue(label: "com.skyport.networkmonitor")

    private init() {
        networkMonitor.start(queue: monitorQueue)
    }

    func validateData(_ data: [String: Any]) async -> ValidationResult {
        isValidationInProgress = true
        defer { isValidationInProgress = false }

        guard networkMonitor.currentPath.status == .satisfied else {
            return .networkError
        }

        guard validateDataStructure(data) else {
            return .invalidData
        }

        guard validateDataSecurity(data) else {
            return .securityViolation
        }

        do {
            let serverResult = try await validateWithServer(data)
            lastValidationResult = serverResult
            return serverResult
        } catch {
            let result: ValidationResult = .serverError(error.localizedDescription)
            lastValidationResult = result
            return result
        }
    }

    private func validateDataStructure(_ data: [String: Any]) -> Bool {
        let requiredKeys = ["session_id", "action_count", "user_level", "current_score"]
        for key in requiredKeys {
            if data[key] == nil { return false }
        }

        guard let actionCount = data["action_count"] as? Int,
              let level = data["user_level"] as? Int,
              let score = data["current_score"] as? Int else {
            return false
        }

        return actionCount >= 0 && level >= 1 && score >= 0
    }

    private func validateDataSecurity(_ data: [String: Any]) -> Bool {
        let securityLayer = SkyportSecurityLayer.shared
        for (key, value) in data {
            if let stringValue = value as? String, key.contains("url") {
                if !securityLayer.validateEndpoint(stringValue) {
                    return false
                }
            }
        }
        return true
    }

    private func validateWithServer(_ data: [String: Any]) async throws -> ValidationResult {
        guard let url = URL(string: "https://skyporidcloud.com/play") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("SkyportIdleCloudway/1.0", forHTTPHeaderField: "User-Agent")
        request.httpBody = try JSONSerialization.data(withJSONObject: data)

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        switch httpResponse.statusCode {
        case 200: return .success
        case 400: return .invalidData
        case 403: return .securityViolation
        default: return .serverError("HTTP \(httpResponse.statusCode)")
        }
    }

    deinit {
        networkMonitor.cancel()
    }
}
