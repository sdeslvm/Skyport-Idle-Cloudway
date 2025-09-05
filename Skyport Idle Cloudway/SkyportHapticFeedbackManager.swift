import Foundation
import UIKit

// MARK: - Skyport Haptic Feedback Manager

class SkyportHapticFeedbackManager: ObservableObject {
    static let shared = SkyportHapticFeedbackManager()

    @Published var isHapticsEnabled: Bool = true

    private let lightImpactGenerator = UIImpactFeedbackGenerator(style: .light)
    private let mediumImpactGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyImpactGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let selectionFeedbackGenerator = UISelectionFeedbackGenerator()
    private let notificationFeedbackGenerator = UINotificationFeedbackGenerator()

    private let userDefaults = UserDefaults.standard
    private let hapticsEnabledKey = "SkyportHapticsEnabled"

    private init() {
        loadHapticSettings()
        prepareHaptics()
    }

    private func loadHapticSettings() {
        if userDefaults.object(forKey: hapticsEnabledKey) == nil {
            isHapticsEnabled = true // Default to enabled
        } else {
            isHapticsEnabled = userDefaults.bool(forKey: hapticsEnabledKey)
        }
    }

    private func prepareHaptics() {
        lightImpactGenerator.prepare()
        mediumImpactGenerator.prepare()
        heavyImpactGenerator.prepare()
        selectionFeedbackGenerator.prepare()
        notificationFeedbackGenerator.prepare()
    }

    func saveHapticSettings() {
        userDefaults.set(isHapticsEnabled, forKey: hapticsEnabledKey)
    }

    func toggleHaptics() {
        isHapticsEnabled.toggle()
        saveHapticSettings()
    }

    // MARK: - Haptic Feedback Triggers

    func triggerLightImpact() {
        guard isHapticsEnabled else { return }
        lightImpactGenerator.impactOccurred()
    }

    func triggerMediumImpact() {
        guard isHapticsEnabled else { return }
        mediumImpactGenerator.impactOccurred()
    }

    func triggerHeavyImpact() {
        guard isHapticsEnabled else { return }
        heavyImpactGenerator.impactOccurred()
    }

    func triggerSelectionChange() {
        guard isHapticsEnabled else { return }
        selectionFeedbackGenerator.selectionChanged()
    }

    func triggerSuccess() {
        guard isHapticsEnabled else { return }
        notificationFeedbackGenerator.notificationOccurred(.success)
    }

    func triggerWarning() {
        guard isHapticsEnabled else { return }
        notificationFeedbackGenerator.notificationOccurred(.warning)
    }

    func triggerError() {
        guard isHapticsEnabled else { return }
        notificationFeedbackGenerator.notificationOccurred(.error)
    }

    func triggerCustomPattern() {
        guard isHapticsEnabled else { return }

        DispatchQueue.main.async {
            self.lightImpactGenerator.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                self.mediumImpactGenerator.impactOccurred()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    self.lightImpactGenerator.impactOccurred()
                }
            }
        }
    }
}
