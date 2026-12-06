import WidgetKit

enum ForecastState {
    case loaded(current: HourlyForecast, upcoming: [HourlyForecast])
    case unavailable
}

// Jedan unos je podatak za jedan trenutak: sustav ga prikazuje u zadano vrijeme.
struct ForecastEntry: TimelineEntry {
    let date: Date
    let cityName: String
    let state: ForecastState
    let unit: TemperatureUnit
    let weekly: WeeklySummary?
}
