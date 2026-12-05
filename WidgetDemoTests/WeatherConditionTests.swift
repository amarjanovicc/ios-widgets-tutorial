import XCTest
@testable import WidgetDemo

final class WeatherConditionTests: XCTestCase {
    func testWeatherCodesMapToConditions() {
        let expectations: [(code: Int, condition: WeatherCondition)] = [
            (0, .clear), (1, .clear), (2, .partlyCloudy), (3, .cloudy),
            (45, .fog), (53, .drizzle), (63, .rain), (81, .rain),
            (73, .snow), (86, .snow), (95, .thunderstorm)
        ]

        for expectation in expectations {
            XCTAssertEqual(WeatherCondition(weatherCode: expectation.code), expectation.condition)
        }
    }

    func testUnknownCodeFallsBackToCloudy() {
        XCTAssertEqual(WeatherCondition(weatherCode: 999), .cloudy)
    }

    func testClearSymbolDependsOnDaytime() {
        XCTAssertEqual(WeatherCondition.clear.symbolName(isDay: true), "sun.max.fill")
        XCTAssertEqual(WeatherCondition.clear.symbolName(isDay: false), "moon.stars.fill")
    }
}
