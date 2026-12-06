import SwiftUI
import WidgetKit

// Gradijent pozadine: u tamnoj temi je tamniji, a bijeli tekst ostaje čitljiv.
private struct WidgetBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }

    private var colors: [Color] {
        switch colorScheme {
        case .dark:
            return [Color(red: 0.05, green: 0.13, blue: 0.30), Color(red: 0.09, green: 0.21, blue: 0.46)]
        default:
            return [Color(red: 0.11, green: 0.29, blue: 0.57), Color(red: 0.17, green: 0.40, blue: 0.73)]
        }
    }
}

struct ForecastWidget: Widget {
    let kind = "ForecastWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ForecastProvider()) { entry in
            ForecastWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground()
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
        unit: .celsius,
        weekly: WeeklySummary(cityID: "varazdin", minimum: -1, maximum: 15, downloadedAt: .now)
    )
    ForecastEntry(date: .now, cityName: "Varaždin", state: .unavailable, unit: .celsius, weekly: nil)
}
