enum CityCatalog {
    static let all: [City] = [
        City(id: "varazdin", name: "Varaždin", latitude: 46.31, longitude: 16.34),
        City(id: "zagreb", name: "Zagreb", latitude: 45.81, longitude: 15.98),
        City(id: "rijeka", name: "Rijeka", latitude: 45.33, longitude: 14.44),
        City(id: "split", name: "Split", latitude: 43.51, longitude: 16.44),
        City(id: "osijek", name: "Osijek", latitude: 45.55, longitude: 18.69)
    ]

    static let defaultCity = all[0]

    static func city(withID id: String) -> City? {
        all.first { $0.id == id }
    }

    static func city(after city: City) -> City {
        guard let index = all.firstIndex(of: city) else {
            return defaultCity
        }
        return all[(index + 1) % all.count]
    }
}
