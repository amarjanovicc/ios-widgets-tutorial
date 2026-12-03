import SwiftUI

struct ForecastWidgetView: View {
    let entry: ForecastEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.cityName)
                .font(.headline)
            Text("\(entry.temperature)°")
                .font(.system(size: 44, weight: .medium))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}
