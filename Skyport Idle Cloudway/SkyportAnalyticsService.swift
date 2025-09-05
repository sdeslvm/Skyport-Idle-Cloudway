import Foundation
import UIKit

// MARK: - Skyport Analytics Service

class SkyportAnalyticsService: ObservableObject {
    static let shared = SkyportAnalyticsService()

    @Published var sessionStartTime: Date = Date()
    @Published var totalPlayTime: TimeInterval = 0
    @Published var totalLaunches: Int = 0
    @Published var crashReports: [CrashReport] = []

    private let userDefaults = UserDefaults.standard
    private let securityLayer = SkyportSecurityLayer.shared

    struct CrashReport: Codable {
        let id: UUID
        let timestamp: Date
        let errorDescription: String
        let deviceInfo: DeviceInfo
    }

    struct DeviceInfo: Codable {
        let model: String
        let osVersion: String
        let appVersion: String
        let memoryUsageMB: Double

        init() {
            self.model = UIDevice.current.model
            self.osVersion = UIDevice.current.systemVersion
            self.appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
            self.memoryUsageMB = SkyportAnalyticsService.getMemoryUsage() / 1024 / 1024
        }
    }

    private init() {
        loadAnalyticsData()
        incrementLaunchCount()
    }

    private func loadAnalyticsData() {
        totalLaunches = userDefaults.integer(forKey: "skyport.analytics.totalLaunches")
        totalPlayTime = userDefaults.double(forKey: "skyport.analytics.totalPlayTime")

        if let crashData = userDefaults.data(forKey: "skyport.analytics.crashReports"),
           let reports = try? JSONDecoder().decode([CrashReport].self, from: crashData) {
            crashReports = reports
        }
    }

    private func incrementLaunchCount() {
        totalLaunches += 1
        userDefaults.set(totalLaunches, forKey: "skyport.analytics.totalLaunches")
    }

    func recordSession(duration: TimeInterval) {
        totalPlayTime += duration
        userDefaults.set(totalPlayTime, forKey: "skyport.analytics.totalPlayTime")
    }

    func recordCrash(error: Error) {
        let newReport = CrashReport(
            id: UUID(),
            timestamp: Date(),
            errorDescription: error.localizedDescription,
            deviceInfo: DeviceInfo()
        )

        crashReports.append(newReport)
        if crashReports.count > 10 { // Keep last 10 reports
            crashReports.removeFirst()
        }
        saveCrashReports()
    }

    private func saveCrashReports() {
        if let data = try? JSONEncoder().encode(crashReports) {
            userDefaults.set(data, forKey: "skyport.analytics.crashReports")
        }
    }

    static func getMemoryUsage() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4

        let result = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }

        return result == KERN_SUCCESS ? Double(info.resident_size) : 0
    }

    func generateAnalyticsReport() -> String {
        return """
        Skyport Idle Cloudway Analytics Report
        --------------------------------------
        Total Launches: \(totalLaunches)
        Total Play Time: \(String(format: "%.2f", totalPlayTime / 60)) minutes
        Session Start: \(sessionStartTime)
        Crash Reports: \(crashReports.count)
        Current Memory Usage: \(String(format: "%.2f", SkyportAnalyticsService.getMemoryUsage() / 1024 / 1024)) MB
        """
    }
}
