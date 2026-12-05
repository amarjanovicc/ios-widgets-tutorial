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
        if family == .systemSmall {
            currentTemperature
            hourlyRow(Array(entry.upcoming.prefix(Style.smallHourCount)))
        } else {
            HStack {
                currentTemperature
                Spacer()
                hourlyRow(entry.upcoming)
                    .frame(maxWidth: 220)
            }
        }
    }

    private var currentTemperature: some View {
        HStack(spacing: 8) {
            icon(for: entry.current)
                .font(.system(size: 30))
            Text(formatted(entry.current.temperature))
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

    private func icon(for hour: HourlyForecast) -> some View {
        Image(systemName: hour.condition.symbolName(isDay: hour.isDay))
            .symbolRenderingMode(.multicolor)
    }

    private func formatted(_ temperature: Double) -> String {
        "\(Int(temperature.rounded()))°"
    }
}
