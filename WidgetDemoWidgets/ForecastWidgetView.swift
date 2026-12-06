import AppIntents
import SwiftUI
import WidgetKit

struct ForecastWidgetView: View {
    private enum Style {
        static let secondaryOpacity = 0.85
        static let smallHourCount = 3
    }

    let entry: ForecastEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            content
            if family != .systemSmall, let weekly = entry.weekly {
                weeklyLine(weekly)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var header: some View {
        HStack {
            Text(entry.cityName)
                .font(.headline)
                .lineLimit(1)
            Spacer()
            if family != .systemSmall {
                Button(intent: ToggleTemperatureUnitIntent()) {
                    Text(entry.unit.symbol)
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.plain)
            }
            Button(intent: NextCityIntent()) {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title3)
            }
            .buttonStyle(.plain)
        }
    }

    // Mali widget prikazuje manje sati od srednjeg.
    @ViewBuilder
    private var content: some View {
        switch entry.state {
        case .loaded(let current, let upcoming):
            if family == .systemSmall {
                currentTemperature(current)
                hourlyRow(Array(upcoming.prefix(Style.smallHourCount)))
            } else {
                HStack {
                    currentTemperature(current)
                    Spacer()
                    hourlyRow(upcoming)
                        .frame(maxWidth: 220)
                }
            }
        case .unavailable:
            Label("Prognoza nije dostupna", systemImage: "wifi.slash")
                .font(.subheadline.weight(.medium))
        }
    }

    private func currentTemperature(_ hour: HourlyForecast) -> some View {
        HStack(spacing: 8) {
            icon(for: hour)
                .font(.system(size: 30))
            Text(formatted(hour.temperature))
                .font(.system(size: 40, weight: .medium))
                .minimumScaleFactor(0.8)
        }
    }

    private func hourlyRow(_ hours: [HourlyForecast]) -> some View {
        HStack(spacing: 0) {
            ForEach(hours, id: \.date) { hour in
                VStack(spacing: 3) {
                    Text(hour.date, format: .dateTime.hour().minute())
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.white.opacity(Style.secondaryOpacity))
                    icon(for: hour)
                        .font(.callout)
                    Text(formatted(hour.temperature))
                        .font(.caption.weight(.semibold))
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func weeklyLine(_ weekly: WeeklySummary) -> some View {
        Text("Tjedan: \(formatted(weekly.minimum)) do \(formatted(weekly.maximum)), preuzeto u \(weekly.downloadedAt, format: .dateTime.hour().minute())")
            .font(.caption)
            .foregroundStyle(.white.opacity(Style.secondaryOpacity))
    }

    private func icon(for hour: HourlyForecast) -> some View {
        Image(systemName: hour.condition.symbolName(isDay: hour.isDay))
            .symbolRenderingMode(.multicolor)
    }

    private func formatted(_ temperature: Double) -> String {
        entry.unit.format(temperature)
    }
}
