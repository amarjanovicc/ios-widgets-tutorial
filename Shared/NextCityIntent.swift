import AppIntents

// Gumb na widgetu: pritisak izvršava ovu radnju, a aplikacija se ne otvara.
struct NextCityIntent: AppIntent {
    static var title: LocalizedStringResource = "Sljedeći grad"

    func perform() async throws -> some IntentResult {
        let store = SharedStore()
        store.selectedCity = CityCatalog.city(after: store.selectedCity)
        return .result()
    }
}
