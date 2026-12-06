import Foundation

// Podaci koje dijele aplikacija i widget. Oba targeta imaju isti App Group.
struct SharedStore {
    private enum Key {
        static let selectedCityID = "selectedCityID"
        static let weeklySummary = "weeklySummary"
        static let temperatureUnit = "temperatureUnit"
    }

    private let defaults: UserDefaults

    // Bez App Group entitlementa suiteName ne uspije i pohrana tiho postaje zasebna za app i widget.
    init(defaults: UserDefaults = UserDefaults(suiteName: AppGroup.identifier) ?? .standard) {
        self.defaults = defaults
    }

    var selectedCity: City {
        get {
            defaults.string(forKey: Key.selectedCityID)
                .flatMap(CityCatalog.city(withID:)) ?? CityCatalog.defaultCity
        }
        nonmutating set { defaults.set(newValue.id, forKey: Key.selectedCityID) }
    }

    var temperatureUnit: TemperatureUnit {
        get {
            defaults.string(forKey: Key.temperatureUnit)
                .flatMap(TemperatureUnit.init(rawValue:)) ?? .celsius
        }
        nonmutating set { defaults.set(newValue.rawValue, forKey: Key.temperatureUnit) }
    }

    var weeklySummary: WeeklySummary? {
        get {
            defaults.data(forKey: Key.weeklySummary)
                .flatMap { try? JSONDecoder().decode(WeeklySummary.self, from: $0) }
        }
        nonmutating set {
            defaults.set(newValue.flatMap { try? JSONEncoder().encode($0) }, forKey: Key.weeklySummary)
        }
    }

    // Tjedni sažetak vrijedi samo za grad za koji je preuzet.
    func weeklySummary(for city: City) -> WeeklySummary? {
        weeklySummary.flatMap { $0.cityID == city.id ? $0 : nil }
    }
}
