import SwiftUI
import WidgetKit

struct ContentView: View {
    let downloader: WeeklyDownloader

    @State private var selectedCity = SharedStore().selectedCity
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            List {
                ForEach(CityCatalog.all) { city in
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

                weeklySection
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

    private var weeklySection: some View {
        Section {
            Button("Preuzmi tjednu prognozu") {
                downloader.start(for: selectedCity)
            }
            .disabled(downloader.state == .downloading)

            Text(statusText)
                .foregroundStyle(.secondary)
        } header: {
            Text("Tjedna prognoza")
        } footer: {
            Text("Preuzimanje se dovršava i kad zatvoriš aplikaciju, a widget se tada sam osvježi.")
        }
    }

    private var statusText: String {
        switch downloader.state {
        case .downloading:
            return "Preuzimanje u tijeku"
        case .failed:
            return "Preuzimanje nije uspjelo"
        case .idle, .finished:
            guard let date = SharedStore().weeklySummary(for: selectedCity)?.downloadedAt else {
                return "Još nije preuzeto"
            }
            return "Preuzeto u \(date.formatted(date: .omitted, time: .shortened))"
        }
    }

    private func select(_ city: City) {
        selectedCity = city
        SharedStore().selectedCity = city
        // Widget je zaseban proces: traži se novo osvježavanje da odmah prikaže novi grad.
        WidgetCenter.shared.reloadAllTimelines()
    }
}
