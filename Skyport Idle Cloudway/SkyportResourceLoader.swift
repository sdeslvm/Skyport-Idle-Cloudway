import Combine
import SwiftUI
import WebKit

// MARK: - Skyport Resource Loader

/// Manages the loading and state of the web view.
final class SkyportResourceLoader: NSObject, ObservableObject {
    // MARK: - Published Properties

    @Published var webStatus: SkyportWebStatus = .standby
    @Published var isLoading: Bool = false
    @Published var loadingProgress: Double = 0.0

    // MARK: - Properties

    let resourceURL: URL
    private var subscriptions = Set<AnyCancellable>()
    private var progressPublisher = PassthroughSubject<Double, Never>()
    private weak var webView: WKWebView?

    // MARK: - Initialization

    init(resourceURL: URL) {
        self.resourceURL = resourceURL
        super.init()
        observeProgress()
    }

    // MARK: - Public Methods

    /// Attaches the web view to the loader.
    func setWebView(_ webView: WKWebView) {
        self.webView = webView
        loadRequest()
    }

    /// Starts monitoring the web view for progress changes.
    func startMonitoring(_ webView: WKWebView) {
        webView.publisher(for: \.estimatedProgress)
            .sink { [weak self] progress in
                self?.progressPublisher.send(progress)
            }
            .store(in: &subscriptions)
    }
    
    /// Handles changes in network connectivity.
    func setConnectivity(isAvailable: Bool) {
        if isAvailable, webStatus == .noConnection {
            loadRequest()
        } else if !isAvailable {
            webStatus = .noConnection
        }
    }

    // MARK: - Private Methods

    /// Initiates the web view loading request.
    private func loadRequest() {
        guard let webView = webView else { return }

        let request = URLRequest(url: resourceURL, timeoutInterval: 20)
        print("[Skyport] Loading URL: \(resourceURL.absoluteString)")
        webStatus = .loading(progress: 0)

        webView.navigationDelegate = self
        webView.load(request)
    }

    /// Observes the loading progress stream.
    private func observeProgress() {
        progressPublisher
            .removeDuplicates()
            .sink { [weak self] progress in
                self?.webStatus = progress < 1.0 ? .loading(progress: progress) : .finished
            }
            .store(in: &subscriptions)
    }
}

// MARK: - WKNavigationDelegate

extension SkyportResourceLoader: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleNavigationError(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleNavigationError(error)
    }

    private func handleNavigationError(_ error: Error) {
        print("[Skyport] Navigation Error: \(error.localizedDescription)")
        webStatus = .error(message: error.localizedDescription)
    }
}
