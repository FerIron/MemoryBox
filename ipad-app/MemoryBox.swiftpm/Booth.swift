import AVFoundation
import UIKit
import WebKit

/// Shows the booth page and does what a web page can't: save straight to the iPad and print without a window.
@MainActor
final class Booth: NSObject, WKScriptMessageHandlerWithReply, WKUIDelegate, WKNavigationDelegate {
    private let album = Album()
    private let printer = BoothPrinter()
    private let pages = PageFiles()
    private weak var web: WKWebView?
    private let start = URL(string: "memorybox://booth/booth.html")!

    func makeWebView() -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.setURLSchemeHandler(pages, forURLScheme: "memorybox")
        config.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "booth")
        config.userContentController.addUserScript(
            WKUserScript(source: bridge(), injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let view = WKWebView(frame: .zero, configuration: config)
        view.uiDelegate = self
        view.navigationDelegate = self
        view.allowsLinkPreview = false
        view.isOpaque = false
        view.backgroundColor = .black
        view.scrollView.bounces = false
        view.scrollView.contentInsetAdjustmentBehavior = .never
        web = view
        Task {
            // asked once, the first time the app opens, so guests never see these questions
            _ = await AVCaptureDevice.requestAccess(for: .video)
            _ = await AVCaptureDevice.requestAccess(for: .audio)
            await PhotosAlbum.ask()
            view.load(URLRequest(url: start))
        }
        return view
    }

    /// The bridge script, with the settings kept in a file in case the iPad clears the page's own copy.
    private func bridge() -> String {
        guard let url = PageFiles.find("bridge.js"), let script = try? String(contentsOf: url, encoding: .utf8) else { return "" }
        let saved = (try? String(contentsOf: Self.settingsFile, encoding: .utf8)) ?? "{}"
        let quoted = (try? JSONEncoder().encode([saved])).flatMap { String(data: $0, encoding: .utf8) } ?? "[\"{}\"]"
        return "window.boothSettings = \(quoted)[0];\n" + script
    }

    private static var settingsFile: URL {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("settings.json")
    }

    // MARK: messages from the page

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) async -> (Any?, String?) {
        guard let m = message.body as? [String: Any], let act = m["do"] as? String else { return (nil, "Unknown request") }
        let name = m["name"] as? String ?? ""
        do {
            switch act {
            case "begin":
                try await album.begin(name)
            case "chunk":
                try await album.add(m["data"] as? String ?? "", to: name)
            case "finish":
                let sent = m["sent"] as? Bool ?? true
                let file = try await album.finish(name, event: m["event"] as? String ?? "", sent: sent, size: m["size"] as? Int ?? 0)
                if sent, m["photos"] as? Bool ?? false { addToPhotos([file]) }
            case "send":
                let files = try await album.send(m["names"] as? [String] ?? [])
                if m["photos"] as? Bool ?? false { addToPhotos(files) }
            case "list":
                let items = await album.list()
                return (["items": items.map { ["name": $0.name, "size": $0.size, "sent": $0.sent] as [String: Any] },
                         "free": await album.free(), "photos": PhotosAlbum.status, "printer": printer.name] as [String: Any], nil)
            case "askPhotos":
                await PhotosAlbum.ask()
            case "openFiles":
                let path = Album.root.path.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? ""
                guard let url = URL(string: "shareddocuments://" + path), await UIApplication.shared.open(url) else {
                    return (nil, "The Files app did not open")
                }
            case "choosePrinter":
                if let web = web { await printer.choose(in: web) }
                return (printer.name, nil)
            case "print":
                guard let data = Data(base64Encoded: m["data"] as? String ?? "") else { return (nil, "The picture could not be read") }
                return (try await printer.print(data), nil)
            case "settings":
                try (m["data"] as? String ?? "{}").write(to: Self.settingsFile, atomically: true, encoding: .utf8)
            default:
                return (nil, "Unknown request")
            }
            return (true, nil)
        } catch {
            return (nil, Album.plain(error))
        }
    }

    // one batch at a time, so the album is only ever made once
    private var photosJob: Task<Void, Never>?
    private func addToPhotos(_ files: [URL]) {
        let before = photosJob
        photosJob = Task { await before?.value; await PhotosAlbum.add(files) }
    }

    // MARK: web view

    /// The iPad has already asked; the page itself doesn't need to ask again.
    func webView(_ webView: WKWebView, decideMediaCapturePermissionsFor origin: WKSecurityOrigin,
                 initiatedBy frame: WKFrameInfo, type: WKMediaCaptureType) async -> WKPermissionDecision {
        .grant
    }

    /// If the iPad runs short of memory the page can stop, so it opens again by itself.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.load(URLRequest(url: start))
    }
}

/// Serves the page from inside the app, so the booth opens with no internet.
final class PageFiles: NSObject, WKURLSchemeHandler {
    static func find(_ name: String) -> URL? {
        let main = Bundle.main.bundleURL
        let inner = ((try? FileManager.default.contentsOfDirectory(at: main, includingPropertiesForKeys: nil)) ?? [])
            .filter { $0.pathExtension == "bundle" }
        return ([main] + inner)
            .flatMap { [$0.appendingPathComponent(name), $0.appendingPathComponent("Resources/" + name)] }
            .first { FileManager.default.fileExists(atPath: $0.path) }
    }

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url, url.lastPathComponent == "booth.html",
              let file = Self.find("booth.html"), let data = try? Data(contentsOf: file),
              let reply = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                          headerFields: ["Content-Type": "text/html; charset=utf-8", "Content-Length": String(data.count)])
        else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        task.didReceive(reply)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}
