import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var selectedCity = SharedStore().selectedCity

    var body: some View {
        NavigationStack {
            List(CityCatalog.all) { city in
                Button {
                    select(city)
                } label: {
                    HStack {
                        Text(city.name)
                        Spacer()
                        if city == selectedCity {
                            Image(systemName: "checkmark")
                        }
                    }
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("Vremenska prognoza")
        }
    }

    private func select(_ city: City) {
        selectedCity = city
        SharedStore().selectedCity = city
        // Widget je zaseban proces: traži se novo osvježavanje da odmah prikaže novi grad.
        WidgetCenter.shared.reloadAllTimelines()
    }
}

#Preview {
    ContentView()
}
