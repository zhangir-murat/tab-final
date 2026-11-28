import SwiftUI
import WebKit

struct OrderingSheet: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    @State private var status: LoadStatus = .loading
    @State private var attempt = 0

    var body: some View {
        NavigationStack {
            ZStack {
                OrderingWebView(url: url, status: $status).id(attempt)
                switch status {
                case .loading:
                    ProgressView("Opening TAB…")
                case .ready:
                    EmptyView()
                case .failed:
                    VStack(spacing: 16) {
                        Text("Couldn’t open TAB").font(.headline)
                        Button("Try again") {
                            status = .loading
                            attempt += 1
                        }
                        Link("Open in browser", destination: url)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.background)
                }
            }
            .navigationTitle("TAB")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private enum LoadStatus {
    case loading, ready, failed
}

private struct OrderingWebView: UIViewRepresentable {
    let url: URL
    @Binding var status: LoadStatus
    @Environment(\.openURL) private var openURL

    func makeCoordinator() -> Coordinator {
        Coordinator(status: $status, openURL: openURL)
    }

    func makeUIView(context: Context) -> WKWebView {
        let view = WKWebView()
        view.navigationDelegate = context.coordinator
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate {
        let status: Binding<LoadStatus>
        let openURL: OpenURLAction

        init(status: Binding<LoadStatus>, openURL: OpenURLAction) {
            self.status = status
            self.openURL = openURL
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            status.wrappedValue = .ready
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            status.wrappedValue = .failed
        }

        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            if (error as? URLError)?.code != .cancelled { status.wrappedValue = .failed }
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let destination = navigationAction.request.url, destination.scheme == "https" else {
                decisionHandler(.cancel)
                return
            }
            if destination.host == TableLink.host, navigationAction.targetFrame != nil {
                decisionHandler(.allow)
            } else {
                if navigationAction.navigationType == .linkActivated { openURL(destination) }
                decisionHandler(.cancel)
            }
        }
    }
}
