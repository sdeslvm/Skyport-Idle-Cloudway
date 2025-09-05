import Foundation
import Combine

// MARK: - Skyport Data Processor

class SkyportDataProcessor: ObservableObject {
    @Published var processingState: DataProcessingState = .idle
    @Published var dataCache: [String: Any] = [:]

    private var processingQueue = DispatchQueue(label: "com.skyport.dataprocessing", qos: .userInitiated)
    private var cancellables = Set<AnyCancellable>()

    enum DataProcessingState: Equatable {
        case idle
        case processing
        case completed
        case failed(Error)

        static func == (lhs: DataProcessingState, rhs: DataProcessingState) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle), (.processing, .processing), (.completed, .completed):
                return true
            case let (.failed(lError), .failed(rError)):
                return lError.localizedDescription == rError.localizedDescription
            default:
                return false
            }
        }
    }

    func processData(_ rawData: Data) -> AnyPublisher<[String: Any], Error> {
        processingState = .processing
        return Future { [weak self] promise in
            self?.processingQueue.async {
                guard let self = self else {
                    promise(.failure(DataProcessingError.processingFailed))
                    return
                }
                
                do {
                    let processedData = try self.parseIncomingData(rawData)
                    DispatchQueue.main.async {
                        self.dataCache.merge(processedData) { _, new in new }
                        self.processingState = .completed
                        promise(.success(processedData))
                    }
                } catch {
                    DispatchQueue.main.async {
                        self.processingState = .failed(error)
                        promise(.failure(error))
                    }
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private func parseIncomingData(_ data: Data) throws -> [String: Any] {
        guard let jsonObject = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw DataProcessingError.invalidDataFormat
        }

        var processedData: [String: Any] = [:]

        if let appConfig = jsonObject["appConfig"] as? [String: Any] {
            processedData["config"] = self.transformAppConfig(appConfig)
        }

        if let userProfile = jsonObject["userProfile"] as? [String: Any] {
            processedData["userProfile"] = self.sanitizeUserProfile(userProfile)
        }

        if let remoteSettings = jsonObject["remoteSettings"] as? [String: Any] {
            processedData["settings"] = self.encryptSettings(remoteSettings)
        }

        return processedData
    }

    private func transformAppConfig(_ config: [String: Any]) -> [String: Any] {
        var transformed: [String: Any] = [:]
        for (key, value) in config {
            let newKey = "skyport.config." + key.lowercased()
            transformed[newKey] = value
        }
        return transformed
    }

    private func sanitizeUserProfile(_ userData: [String: Any]) -> [String: Any] {
        var sanitized: [String: Any] = [:]
        let allowedKeys = ["id", "username", "level", "score", "items"]
        
        for key in allowedKeys {
            if let value = userData[key] {
                sanitized["user.\(key)"] = value
            }
        }
        return sanitized
    }

    private func encryptSettings(_ settings: [String: Any]) -> [String: Any] {
        var encrypted: [String: Any] = [:]
        for (key, value) in settings {
            if let stringValue = value as? String {
                encrypted[key] = SkyportSecurityLayer.shared.encrypt(stringValue)
            } else {
                encrypted[key] = value
            }
        }
        return encrypted
    }

    func clearCache() {
        dataCache.removeAll()
        processingState = .idle
    }

    func getCachedData(for key: String) -> Any? {
        return dataCache[key]
    }
}

// MARK: - Data Processing Error

enum DataProcessingError: Error, LocalizedError {
    case invalidDataFormat
    case processingFailed
    case cacheMiss

    var errorDescription: String? {
        switch self {
        case .invalidDataFormat:
            return "Invalid data format received."
        case .processingFailed:
            return "Data processing failed unexpectedly."
        case .cacheMiss:
            return "Requested data not found in cache."
        }
    }
}
