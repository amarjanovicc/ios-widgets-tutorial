import Foundation

// Podaci koje dijele aplikacija i widget. Oba targeta imaju isti App Group.
struct SharedStore {
    private enum Key {
        static let selectedCityID = "selectedCityID"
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
}
