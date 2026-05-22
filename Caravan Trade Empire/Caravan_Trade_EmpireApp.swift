import SwiftUI

@main
struct CaravanTradeEmpireApp: App {
    @State private var caravanLinkReady: Bool? = nil
    @StateObject private var store = CaravanStore()

    private let caravanSourceLink = "https://example.com"
    private let caravanCheckToken = "example"

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = caravanLinkReady {
                    if ready {
                        CaravanWebPanel(caravanURLString: caravanSourceLink)
                            .edgesIgnoringSafeArea(.all)
                    } else {
                        ContentView()
                            .environmentObject(store)
                    }
                } else {
                    CaravanLoadingScreen()
                        .onAppear { caravanCheckLink() }
                }
            }
            .preferredColorScheme(.light)
        }
    }

    private func caravanCheckLink() {
        guard let url = URL(string: caravanSourceLink) else {
            caravanLinkReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let tracker = CaravanRedirectTracker(checkToken: caravanCheckToken)
        let session = URLSession(configuration: .default, delegate: tracker, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if tracker.foundCheckToken {
                    caravanLinkReady = false; return
                }
                if let finalURL = tracker.resolvedURL?.absoluteString,
                   finalURL.contains(caravanCheckToken) {
                    caravanLinkReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(caravanCheckToken) {
                    caravanLinkReady = false; return
                }
                if error != nil {
                    caravanLinkReady = false; return
                }
                caravanLinkReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if caravanLinkReady == nil { caravanLinkReady = false }
        }
    }
}

final class CaravanRedirectTracker: NSObject, URLSessionTaskDelegate {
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
