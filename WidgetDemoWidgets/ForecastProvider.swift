import WidgetKit

struct ForecastProvider: TimelineProvider {
    private let store = SharedStore()

    // Prikazuje se u galeriji widgeta i dok se podaci još učitavaju.
    func placeholder(in context: Context) -> ForecastEntry {
        makeEntry()
    }

    func getSnapshot(in context: Context, completion: @escaping (ForecastEntry) -> Void) {
        completion(makeEntry())
    }

    // Sustav zove ovu metodu kad mu treba novi sadržaj. Grad čitamo iz zajedničke pohrane.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
        completion(Timeline(entries: [makeEntry()], policy: .never))
    }

    private func makeEntry() -> ForecastEntry {
        ForecastEntry(date: .now, cityName: store.selectedCity.name, temperature: 10)
    }
}
