import WidgetKit

struct ForecastProvider: TimelineProvider {
    private enum Schedule {
        static let interval: TimeInterval = 6 * 3600
        static let retryInterval: TimeInterval = 5 * 60
        static let entryCount = 12
        static let upcomingCount = 5
    }

    private let store = SharedStore()
    private let weather = WeatherService()

    // Prikazuje se u galeriji widgeta i dok se podaci još učitavaju.
    func placeholder(in context: Context) -> ForecastEntry {
        let hours = (0...Schedule.upcomingCount).map { hour in
            HourlyForecast(
                date: .now.addingTimeInterval(Double(hour) * 3600),
                temperature: 10,
                condition: .partlyCloudy,
                isDay: true
            )
        }
        return ForecastEntry(
            date: .now,
            cityName: CityCatalog.defaultCity.name,
            state: .loaded(current: hours[0], upcoming: Array(hours.dropFirst())),
            unit: .celsius,
            weekly: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (ForecastEntry) -> Void) {
        completion(placeholder(in: context))
    }

    // Sustav zove ovu metodu kad mu treba novi sadržaj, i kad aplikacija ne radi.
    func getTimeline(in context: Context, completion: @escaping (Timeline<ForecastEntry>) -> Void) {
        Task {
            completion(await makeTimeline(for: store.selectedCity))
        }
    }

    private func makeTimeline(for city: City) async -> Timeline<ForecastEntry> {
        do {
            let hours = try await weather.hourlyForecast(for: city)
            let entries = makeEntries(for: city, hours: hours)

            // Iz jednog zahtjeva pripremamo više sati unaprijed, a sustav traži nove unose nakon 6 sati.
            let nextRefresh = Date.now.addingTimeInterval(Schedule.interval)
            return Timeline(entries: entries, policy: .after(nextRefresh))
        } catch {
            return makeUnavailableTimeline(for: city)
        }
    }

    // Bez mreže widget to prikaže i pokuša ponovno za 5 minuta.
    private func makeUnavailableTimeline(for city: City) -> Timeline<ForecastEntry> {
        let entry = ForecastEntry(
            date: .now,
            cityName: city.name,
            state: .unavailable,
            unit: store.temperatureUnit,
            weekly: store.weeklySummary(for: city)
        )
        let nextRefresh = Date.now.addingTimeInterval(Schedule.retryInterval)
        return Timeline(entries: [entry], policy: .after(nextRefresh))
    }

    // Po jedan unos za svaki sat unaprijed, počevši od sata u kojem se nalazimo.
    private func makeEntries(for city: City, hours: [HourlyForecast]) -> [ForecastEntry] {
        guard let currentIndex = hours.lastIndex(where: { $0.date <= .now }) else {
            return []
        }

        let lastIndex = min(currentIndex + Schedule.entryCount, hours.count)

        return (currentIndex..<lastIndex).map { index in
            makeEntry(for: city, hours: hours, index: index, isCurrent: index == currentIndex)
        }
    }

    private func makeEntry(for city: City, hours: [HourlyForecast], index: Int, isCurrent: Bool) -> ForecastEntry {
        let upcoming = hours.dropFirst(index + 1).prefix(Schedule.upcomingCount)

        return ForecastEntry(
            date: isCurrent ? .now : hours[index].date,
            cityName: city.name,
            state: .loaded(current: hours[index], upcoming: Array(upcoming)),
            unit: store.temperatureUnit,
            weekly: store.weeklySummary(for: city)
        )
    }
}
