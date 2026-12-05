import UIKit

final class AppDelegate: NSObject, UIApplicationDelegate {
    let downloader = WeeklyDownloader()

    // Sustav zove ovu metodu kad pokrene aplikaciju zbog završenog pozadinskog preuzimanja.
    func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void
    ) {
        downloader.backgroundCompletionHandler = completionHandler
    }
}
