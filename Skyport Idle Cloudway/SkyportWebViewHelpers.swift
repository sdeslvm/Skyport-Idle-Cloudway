import Foundation
import WebKit
import SwiftUI
import UIKit

// MARK: - Skyport WebView Builder

/// A builder class for creating and configuring WKWebView instances.
class SkyportWebViewBuilder {
    /// Creates a new WKWebViewConfiguration with default settings.
    static func buildConfiguration() -> WKWebViewConfiguration {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.suppressesIncrementalRendering = false
        
        let preferences = WKWebpagePreferences()
        preferences.allowsContentJavaScript = true
        config.defaultWebpagePreferences = preferences
        
        return config
    }
    
    /// Configures a WKWebView with standard app settings.
    static func configure(_ webView: WKWebView) {
        webView.isOpaque = false
        webView.backgroundColor = UIColor.clear
        webView.scrollView.isScrollEnabled = true
        webView.scrollView.bounces = false
        webView.allowsBackForwardNavigationGestures = true
        
        // Enable file access for local development if needed
        #if DEBUG
        webView.configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
        webView.configuration.setValue(true, forKey: "allowUniversalAccessFromFileURLs")
        #endif
    }
}

// MARK: - Skyport Web Data Manager

/// Manages web data, such as cache and cookies.
class SkyportWebDataManager {
    /// Clears all website data.
    static func clearAllData() {
        let dataTypes: Set<String> = [
            WKWebsiteDataTypeDiskCache,
            WKWebsiteDataTypeMemoryCache,
            WKWebsiteDataTypeCookies,
            WKWebsiteDataTypeLocalStorage
        ]
        
        WKWebsiteDataStore.default().removeData(ofTypes: dataTypes, modifiedSince: .distantPast) {}
    }
    
    /// Returns the default website data store.
    static func getDefaultDataStore() -> WKWebsiteDataStore {
        return .default()
    }
}
