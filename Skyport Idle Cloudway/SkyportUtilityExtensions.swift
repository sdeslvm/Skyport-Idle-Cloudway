import Foundation
import SwiftUI
import WebKit

// MARK: - Generic Application-wide Extensions

extension String {
    var obfuscated: String {
        return SkyportSecurityLayer.shared.obfuscate(self)
    }

    var deobfuscated: String {
        return SkyportSecurityLayer.shared.deobfuscate(self)
    }

    func isValidURL() -> Bool {
        return SkyportSecurityLayer.shared.validateEndpoint(self)
    }
}

extension UserDefaults {
    func setSecureValue(_ value: String, forKey key: String) {
        let encrypted = SkyportSecurityLayer.shared.encrypt(value)
        self.set(encrypted, forKey: "skyport.secure.\(key)")
    }

    func secureString(forKey key: String) -> String? {
        guard let encrypted = self.string(forKey: "skyport.secure.\(key)") else { return nil }
        return SkyportSecurityLayer.shared.decrypt(encrypted)
    }
}

// MARK: - Application Constants

struct SkyportConstants {
    static let appVersion = "1.0.0"
    static let buildNumber = "1"
    static let apiVersion = "v1"
    static let maxRequestRetries = 3
    static let requestTimeout: TimeInterval = 20.0

    struct Endpoints {
        static let base = "https://skyporidcloud.com"
        static let main = "\(base)/play"
        static let api = "\(base)/api/\(apiVersion)"
        static let config = "\(api)/configuration"
        static let telemetry = "\(api)/telemetry"
    }

    struct StorageKeys {
        static let sessionID = "skyportSessionID"
        static let userPreferences = "skyportUserPreferences"
        static let appData = "skyportApplicationData"
        static let lastScore = "skyportLastScore"
    }
}

// MARK: - Analytics Service

struct SkyportAnalytics {
    static func trackEvent(_ name: String, parameters: [String: Any] = [:]) {
        let timestamp = Date().timeIntervalSince1970
        let event = [
            "name": name,
            "timestamp": timestamp,
            "params": parameters
        ] as [String: Any]

        var storedEvents = UserDefaults.standard.array(forKey: "skyport_events") as? [[String: Any]] ?? []
        storedEvents.append(event)
        UserDefaults.standard.set(storedEvents, forKey: "skyport_events")
    }

    static func flushEvents() {
        UserDefaults.standard.removeObject(forKey: "skyport_events")
    }
}
