import SwiftUI
import WidgetKit

struct ContentView: View {
    @State private var selectedCity = SharedStore().selectedCity
    @Environment(\.scenePhase) private var scenePhase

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
            .onChange(of: scenePhase) { _, newPhase in
                // Gumb na widgetu mogao je promijeniti grad dok je aplikacija bila u pozadini.
                if newPhase == .active {
                    selectedCity = SharedStore().selectedCity
                }
            }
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
