import WidgetKit

struct ForecastProvider: TimelineProvider {
    private enum Schedule {
        static let interval: TimeInterval = 6 * 3600
        static let entryCount = 12
    }

    private let store = SharedStore()

    // Prikazuje se u galeriji widgeta i dok se podaci još učitavaju.
    func placeholder(in context: Context) -> ForecastEntry {
        makeEntry(hourOffset: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (ForecastEntry) -> Void) {
        completion(makeEntry(hourOffset: 0))
    }

    // Sustav zove ovu metodu kad mu treba novi sadržaj, i kad aplikacija ne radi.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
        let entries = (0..<Schedule.entryCount).map(makeEntry(hourOffset:))
        // Unosi pokrivaju 12 sati unaprijed, a sustav traži nove nakon 6 sati.
        let nextRefresh = Date.now.addingTimeInterval(Schedule.interval)
        completion(Timeline(entries: entries, policy: .after(nextRefresh)))
    }

    // Temperature su za sada izmišljene: svaki sat je za stupanj toplije.
    private func makeEntry(hourOffset: Int) -> ForecastEntry {
        ForecastEntry(
            date: Date.now.addingTimeInterval(Double(hourOffset) * 3600),
            cityName: store.selectedCity.name,
            temperature: 10 + hourOffset
        )
    }
}
