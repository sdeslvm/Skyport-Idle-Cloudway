import Foundation

// MARK: - Skyport Web Status

/// Represents the various states of the web view loading process.
enum SkyportWebStatus: Equatable {
    case standby
    case loading(progress: Double)
    case finished
    case error(message: String)
    case noConnection

    // MARK: - Computed Properties

    /// Returns the loading progress if the status is `loading`.
    var progress: Double? {
        guard case let .loading(value) = self else { return nil }
        return value
    }

    /// A Boolean value indicating whether the status is `finished`.
    var isSuccessful: Bool {
        if case .finished = self { return true }
        return false
    }

    /// A Boolean value indicating whether the status is an error state.
    var hasError: Bool {
        switch self {
        case .error, .noConnection: return true
        default: return false
        }
    }

    /// Returns the error message if the status is `error`.
    var errorMessage: String? {
        guard case let .error(message) = self else { return nil }
        return message
    }

    /// A debug-friendly description of the status.
    var debugDescription: String {
        switch self {
        case .standby:
            return "Standby"
        case .loading(let progress):
            return "Loading \(Int(progress * 100))%"
        case .finished:
            return "Finished"
        case .error(let message):
            return "Error: \(message)"
        case .noConnection:
            return "No Connection"
        }
    }
}
