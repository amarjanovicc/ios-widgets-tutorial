import Foundation
import Observation
import WidgetKit

// NSObject je potreban jer sustav zove metode delegata (URLSessionDownloadDelegate).
@Observable
final class WeeklyDownloader: NSObject, URLSessionDownloadDelegate {
    enum State {
        case idle
        case downloading
        case finished
        case failed
    }

    private(set) var state = State.idle
    var backgroundCompletionHandler: (() -> Void)?

    private let store = SharedStore()

    // Pozadinsku sesiju vodi sustav, pa preuzimanje završi i kad aplikacija ne radi.
    // lazy jer delegate: self smije postojati tek nakon super.init(); @ObservationIgnored jer @Observable ne podržava lazy.
    @ObservationIgnored
    private lazy var session = URLSession(
        configuration: .background(withIdentifier: "hr.foi.rampu.widgetdemo.weekly"),
        delegate: self,
        delegateQueue: .main
    )

    override init() {
        super.init()
        // Sesija se mora stvoriti pri pokretanju da sustav može isporučiti rezultat.
        _ = session
    }

    func start(for city: City) {
        let address = "https://api.open-meteo.com/v1/forecast?latitude=\(city.latitude)&longitude=\(city.longitude)"
            + "&daily=temperature_2m_max,temperature_2m_min&forecast_days=7"

        guard let url = URL(string: address) else {
            state = .failed
            return
        }

        state = .downloading
        let task = session.downloadTask(with: url)
        // Grad zapisujemo u zadatak jer se aplikacija može ponovno pokrenuti prije kraja preuzimanja.
        task.taskDescription = city.id
        task.resume()
    }

    func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didFinishDownloadingTo location: URL
    ) {
        // Datoteku treba pročitati odmah: sustav je briše čim se ova metoda vrati.
        guard let cityID = downloadTask.taskDescription,
              let data = try? Data(contentsOf: location),
              let summary = try? WeeklySummary(json: data, cityID: cityID, downloadedAt: .now) else {
            state = .failed
            return
        }

        store.weeklySummary = summary
        WidgetCenter.shared.reloadAllTimelines()
        state = .finished
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if error != nil {
            state = .failed
        }
    }

    func urlSessionDidFinishEvents(forBackgroundURLSession session: URLSession) {
        backgroundCompletionHandler?()
        backgroundCompletionHandler = nil
    }
}
