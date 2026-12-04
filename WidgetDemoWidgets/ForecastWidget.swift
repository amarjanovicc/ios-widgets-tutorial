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
        .description("Prikazuje temperaturu za odabrani grad.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

#Preview(as: .systemSmall) {
    ForecastWidget()
} timeline: {
    ForecastEntry(date: .now, cityName: "Varaždin", temperature: 10)
    ForecastEntry(date: .now.addingTimeInterval(3600), cityName: "Varaždin", temperature: 11)
    ForecastEntry(date: .now.addingTimeInterval(7200), cityName: "Varaždin", temperature: 12)
}
