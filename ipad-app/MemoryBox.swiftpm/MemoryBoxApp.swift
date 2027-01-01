import SwiftUI
import WebKit

@main
struct MemoryBoxApp: App {
    var body: some Scene {
        WindowGroup {
            BoothView()
                .ignoresSafeArea()
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
                .defersSystemGestures(on: .all)
                // the booth stays awake for the whole event
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        }
    }
}

struct BoothView: UIViewRepresentable {
    func makeCoordinator() -> Booth { Booth() }
    func makeUIView(context: Context) -> WKWebView { context.coordinator.makeWebView() }
    func updateUIView(_ view: WKWebView, context: Context) {}
}
