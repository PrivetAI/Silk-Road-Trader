import SwiftUI

@main
struct SilkRoadTraderApp: App {
    @State private var silkRoadLinkReady: Bool? = nil
    @StateObject private var store = CaravanStore()

    private let silkRoadSourceLink = "https://silkroadtrader.org/click.php"
    private let silkRoadCheckToken = "termsfeed.com"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = silkRoadLinkReady {
                    if ready {
                        SilkRoadWebPanel(silkRoadURLString: silkRoadSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else {
                        ContentView()
                            .environmentObject(store)
                    }
                } else {
                    CaravanLoadingScreen()
                        .onAppear { silkRoadCheckLink() }
                }
            }
            .preferredColorScheme(.light)
        }
    }

    private func silkRoadCheckLink() {
        guard let url = URL(string: silkRoadSourceLink) else {
            silkRoadLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = SilkRoadRedirectTracker(checkToken: silkRoadCheckToken)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckToken {
                    silkRoadLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(silkRoadCheckToken) {
                    silkRoadLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(silkRoadCheckToken) {
                    silkRoadLinkReady = false; return
                }
                if error != nil {
                    silkRoadLinkReady = false; return
                }
                // Only transition to "ready" if the 5-second timeout has not already fired.
                if silkRoadLinkReady == nil { silkRoadLinkReady = true }
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if silkRoadLinkReady == nil { silkRoadLinkReady = false }
        }
    }
}

final class SilkRoadRedirectTracker: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckToken = false
    private let checkToken: String
    init(checkToken: String) { self.checkToken = checkToken }
    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkToken) {
            foundCheckToken = true
        }
        resolvedURL = request.url
        completionHandler(request) // never stop the chain
    }
}
