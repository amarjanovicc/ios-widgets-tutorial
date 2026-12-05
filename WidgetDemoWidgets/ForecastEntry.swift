import WidgetKit

// Jedan unos je podatak za jedan trenutak: sustav ga prikazuje u zadano vrijeme.
struct ForecastEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let current: HourlyForecast
    let upcoming: [HourlyForecast]
}
