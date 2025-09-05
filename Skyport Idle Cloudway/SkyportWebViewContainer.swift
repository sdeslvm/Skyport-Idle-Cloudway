import SwiftUI
import WebKit
import Combine
import UIKit

// MARK: - Skyport Container View

/// A custom view with a solid sky-themed background.
final class SkyportContainerView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBackgroundColor()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupBackgroundColor()
    }

    private func setupBackgroundColor() {
        self.backgroundColor = UIColor(hex: "#4CC1FF")
    }
}

// MARK: - Skyport Web View Container

struct SkyportWebViewContainer: UIViewRepresentable {
    let url: URL
    @StateObject private var resourceLoader: SkyportResourceLoader

    init(url: URL) {
        self.url = url
        _resourceLoader = StateObject(wrappedValue: SkyportResourceLoader(resourceURL: url))
    }

    func makeCoordinator() -> SkyportWebCoordinator {
        SkyportWebCoordinator { [weak resourceLoader] status in
            DispatchQueue.main.async {
                resourceLoader?.webStatus = status
            }
        }
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = SkyportWebViewBuilder.buildConfiguration()
        let webView = WKWebView(frame: .zero, configuration: configuration)

        SkyportWebViewBuilder.configure(webView)
        
        let containerView = SkyportContainerView()
        containerView.addSubview(webView)
        webView.frame = containerView.bounds
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]

        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        resourceLoader.setWebView(webView)
        resourceLoader.startMonitoring(webView)

        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        // No update logic needed for now
    }
}
