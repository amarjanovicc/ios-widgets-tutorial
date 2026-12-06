// Podaci se uvijek čuvaju u °C, a u jedinicu koju je korisnik odabrao pretvaraju se tek pri prikazu.
enum TemperatureUnit: String, CaseIterable, Identifiable {
    case celsius
    case fahrenheit

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .celsius: return "°C"
        case .fahrenheit: return "°F"
        }
    }

    var toggled: TemperatureUnit {
        self == .celsius ? .fahrenheit : .celsius
    }

    func convert(_ celsius: Double) -> Double {
        switch self {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9 / 5 + 32
        }
    }

    func format(_ celsius: Double) -> String {
        "\(Int(convert(celsius).rounded()))°"
    }
}
