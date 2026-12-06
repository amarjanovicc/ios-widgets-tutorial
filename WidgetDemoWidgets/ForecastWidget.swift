import SwiftUI
import WidgetKit

struct ForecastWidget: Widget {
    private enum Background {
        static let top = Color(red: 0.11, green: 0.29, blue: 0.57)
        static let bottom = Color(red: 0.17, green: 0.40, blue: 0.73)
    }

    let kind = "ForecastWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ForecastProvider()) { entry in
            ForecastWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: [Background.top, Background.bottom], startPoint: .top, endPoint: .bottom)
                }
        }
        .configurationDisplayName("Vremenska prognoza")
        .description("Prikazuje temperaturu i prognozu po satima za odabrani grad.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemMedium) {
    ForecastWidget()
} timeline: {
    ForecastEntry(
        date: .now,
        cityName: "Varaždin",
        state: .loaded(
            current: HourlyForecast(date: .now, temperature: 12.4, condition: .partlyCloudy, isDay: true),
            upcoming: (1...5).map { hour in
                HourlyForecast(
                    date: .now.addingTimeInterval(Double(hour) * 3600),
                    temperature: 12 - Double(hour),
                    condition: .cloudy,
                    isDay: true
                )
            }
        ),
        weekly: WeeklySummary(cityID: "varazdin", minimum: -1, maximum: 15, downloadedAt: .now)
    )
    ForecastEntry(date: .now, cityName: "Varaždin", state: .unavailable, weekly: nil)
}
