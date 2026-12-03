import WidgetKit

struct ForecastProvider: TimelineProvider {
    private let entry = ForecastEntry(date: .now, cityName: "Varaždin", temperature: 10)

    // Prikazuje se u galeriji widgeta i dok se podaci još učitavaju.
    func placeholder(in context: Context) -> ForecastEntry {
        entry
    }

    func getSnapshot(in context: Context, completion: @escaping (ForecastEntry) -> Void) {
        completion(entry)
    }

    // Sustav zove ovu metodu kad mu treba novi sadržaj. Za sada je on uvijek isti.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
        completion(Timeline(entries: [entry], policy: .never))
    }
}
