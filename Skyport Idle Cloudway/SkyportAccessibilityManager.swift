import Foundation
import SwiftUI
import UIKit

// MARK: - Skyport Accessibility Manager

class SkyportAccessibilityManager: ObservableObject {
    static let shared = SkyportAccessibilityManager()

    @Published var isVoiceOverEnabled: Bool = UIAccessibility.isVoiceOverRunning
    @Published var isReduceMotionEnabled: Bool = UIAccessibility.isReduceMotionEnabled
    @Published var isHighContrastEnabled: Bool = UIAccessibility.isDarkerSystemColorsEnabled
    @Published var fontSizeMultiplier: CGFloat = 1.0

    private var voiceOverObserver: Any?
    private var reduceMotionObserver: Any?

    private init() {
        updateAccessibilitySettings()
        setupAccessibilityNotifications()
    }

    private func updateAccessibilitySettings() {
        self.isVoiceOverEnabled = UIAccessibility.isVoiceOverRunning
        self.isReduceMotionEnabled = UIAccessibility.isReduceMotionEnabled
        self.isHighContrastEnabled = UIAccessibility.isDarkerSystemColorsEnabled
        self.fontSizeMultiplier = UIAccessibility.prefersCrossFadeTransitions ? 1.3 : 1.0
    }

    private func setupAccessibilityNotifications() {
        voiceOverObserver = NotificationCenter.default.addObserver(
            forName: UIAccessibility.voiceOverStatusDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isVoiceOverEnabled = UIAccessibility.isVoiceOverRunning
        }

        reduceMotionObserver = NotificationCenter.default.addObserver(
            forName: UIAccessibility.reduceMotionStatusDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.isReduceMotionEnabled = UIAccessibility.isReduceMotionEnabled
        }
    }

    func getAccessibilityLabel(for element: String) -> String {
        switch element {
        case "main_action_button":
            return "Main action button. Tap to proceed."
        case "item_collection":
            return "Item collection. Displays your items."
        case "settings_button":
            return "Settings. Tap to open application settings."
        case "score_display":
            return "Score display. Shows your current score."
        default:
            return element
        }
    }

    func getAccessibilityHint(for element: String) -> String {
        switch element {
        case "main_action_button":
            return "Double tap to activate."
        case "item_collection":
            return "Double tap to view details."
        case "settings_button":
            return "Double tap to open the settings menu."
        default:
            return ""
        }
    }

    func announce(_ message: String) {
        if isVoiceOverEnabled {
            UIAccessibility.post(notification: .announcement, argument: message)
        }
    }

    func focus(on element: Any?) {
        if isVoiceOverEnabled {
            UIAccessibility.post(notification: .layoutChanged, argument: element)
        }
    }

    deinit {
        if let observer = voiceOverObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        if let observer = reduceMotionObserver {
            NotificationCenter.default.removeObserver(observer)
        }
    }
}
