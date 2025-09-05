import Foundation
import UIKit

// MARK: - Skyport Error Handler

class SkyportErrorHandler: ObservableObject {
    static let shared = SkyportErrorHandler()

    @Published var currentError: SkyportError?
    @Published var errorHistory: [ErrorLog] = []

    private let analyticsService = SkyportAnalyticsService.shared
    private let hapticManager = SkyportHapticFeedbackManager.shared

    enum SkyportError: LocalizedError, Equatable {
        case networkUnavailable
        case invalidData
        case securityValidationFailed
        case webViewLoadFailed(String)
        case audioSystemFailed
        case permissionDenied(String)
        case unknown(String)

        var errorDescription: String? {
            switch self {
            case .networkUnavailable: return "Network is unavailable. Please check your connection."
            case .invalidData: return "Invalid application data. Please try restarting."
            case .securityValidationFailed: return "Security validation failed. Please contact support."
            case .webViewLoadFailed(let details): return "Failed to load content: \(details)"
            case .audioSystemFailed: return "Failed to initialize the audio system."
            case .permissionDenied(let permission): return "Access to \(permission) was denied. Please check your settings."
            case .unknown(let message): return "An unexpected error occurred: \(message)"
            }
        }

        var recoverySuggestion: String? {
            switch self {
            case .networkUnavailable: return "Please check your Wi-Fi or cellular connection."
            case .invalidData: return "A restart of the application may resolve the issue."
            case .securityValidationFailed: return "Ensure you have the latest version of the app."
            case .webViewLoadFailed: return "Check your internet connection and try again."
            case .audioSystemFailed: return "Restart the app or check your device's audio settings."
            case .permissionDenied: return "Open Settings > Privacy and grant the required permissions."
            case .unknown: return "Restarting the app may help. If the issue persists, contact support."
            }
        }
    }

    struct ErrorLog: Codable, Identifiable {
        let id: UUID
        let timestamp: Date
        let error: String
        let context: String

        init(error: SkyportError, context: String = "") {
            self.id = UUID()
            self.timestamp = Date()
            self.error = error.localizedDescription
            self.context = context
        }
    }

    private init() {}

    func handleError(_ error: SkyportError, context: String = "") {
        DispatchQueue.main.async {
            self.currentError = error
            self.errorHistory.append(ErrorLog(error: error, context: context))

            if self.errorHistory.count > 50 { // Keep last 50 errors
                self.errorHistory.removeFirst()
            }

            let nsError = NSError(domain: "com.skyport.error", code: self.getErrorCode(for: error), userInfo: [NSLocalizedDescriptionKey: error.localizedDescription])
            self.analyticsService.recordCrash(error: nsError)
            self.hapticManager.triggerError()
        }
    }

    private func getErrorCode(for error: SkyportError) -> Int {
        switch error {
        case .networkUnavailable: return 1001
        case .invalidData: return 1002
        case .securityValidationFailed: return 1003
        case .webViewLoadFailed: return 1004
        case .audioSystemFailed: return 1005
        case .permissionDenied: return 1006
        case .unknown: return 9999
        }
    }

    func clearCurrentError() {
        currentError = nil
    }

    func clearErrorHistory() {
        errorHistory.removeAll()
    }

    func getErrorReport() -> String {
        let recentErrors = errorHistory.suffix(10)
        var report = "Skyport Idle Cloudway Error Report\n"
        report += "------------------------------------\n"
        report += "Recent Errors (\(recentErrors.count)):\n\n"

        for log in recentErrors {
            report += "[\(log.timestamp)] - \(log.error)\n"
            if !log.context.isEmpty {
                report += "  Context: \(log.context)\n"
            }
            report += "\n"
        }
        return report
    }
}
