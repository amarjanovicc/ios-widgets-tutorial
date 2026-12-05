import SwiftUI

@main
struct WidgetDemoApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView(downloader: appDelegate.downloader)
        }
    }
}
