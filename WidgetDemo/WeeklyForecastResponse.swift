import Foundation

// Odgovor Open-Meteo API-ja za tjednu prognozu.
struct WeeklyForecastResponse: Decodable {
    let daily: DailyTemperatures

    struct DailyTemperatures: Decodable {
        let maximums: [Double]
        let minimums: [Double]

        // Imena u JSON-u ne odgovaraju Swift imenima, pa ih navodimo izravno.
        enum CodingKeys: String, CodingKey {
            case maximums = "temperature_2m_max"
            case minimums = "temperature_2m_min"
        }
    }
}

extension WeeklySummary {
    init(json: Data, cityID: String, downloadedAt: Date) throws {
        let daily = try JSONDecoder().decode(WeeklyForecastResponse.self, from: json).daily

        guard let maximum = daily.maximums.max(), let minimum = daily.minimums.min() else {
            throw URLError(.cannotParseResponse)
        }

        self.init(cityID: cityID, minimum: minimum, maximum: maximum, downloadedAt: downloadedAt)
    }
}
