import Foundation

struct WeatherService {
    private struct Response: Decodable {
        struct Hourly: Decodable {
            let time: [TimeInterval]
            let temperatures: [Double]
            let weatherCodes: [Int]
            let isDay: [Int]

            // Imena u odgovoru API-ja razlikuju se od naših.
            enum CodingKeys: String, CodingKey {
                case time
                case temperatures = "temperature_2m"
                case weatherCodes = "weather_code"
                case isDay = "is_day"
            }
        }

        let hourly: Hourly
    }

    func hourlyForecast(for city: City) async throws -> [HourlyForecast] {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")
        components?.queryItems = [
            URLQueryItem(name: "latitude", value: String(city.latitude)),
            URLQueryItem(name: "longitude", value: String(city.longitude)),
            URLQueryItem(name: "hourly", value: "temperature_2m,weather_code,is_day"),
            URLQueryItem(name: "forecast_days", value: "2"),
            URLQueryItem(name: "timeformat", value: "unixtime")
        ]

        guard let url = components?.url else {
            throw URLError(.badURL)
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let hourly = try JSONDecoder().decode(Response.self, from: data).hourly

        return hourly.time.indices.map { index in
            HourlyForecast(
                date: Date(timeIntervalSince1970: hourly.time[index]),
                temperature: hourly.temperatures[index],
                condition: WeatherCondition(weatherCode: hourly.weatherCodes[index]),
                isDay: hourly.isDay[index] == 1
            )
        }
    }
}
