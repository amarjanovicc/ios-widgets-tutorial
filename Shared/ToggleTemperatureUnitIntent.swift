import AppIntents

// Drugi gumb na widgetu: mijenja jedinicu između °C i °F, a aplikacija se ne otvara.
struct ToggleTemperatureUnitIntent: AppIntent {
    static var title: LocalizedStringResource = "Promijeni jedinicu"

    func perform() async throws -> some IntentResult {
        let store = SharedStore()
        store.temperatureUnit = store.temperatureUnit.toggled
        return .result()
    }
}
