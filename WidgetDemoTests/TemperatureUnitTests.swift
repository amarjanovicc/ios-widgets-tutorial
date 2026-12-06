import XCTest
@testable import WidgetDemo

final class TemperatureUnitTests: XCTestCase {
    func testCelsiusStaysTheSame() {
        XCTAssertEqual(TemperatureUnit.celsius.format(12.4), "12°")
    }

    func testFahrenheitConversion() {
        XCTAssertEqual(TemperatureUnit.fahrenheit.convert(0), 32)
        XCTAssertEqual(TemperatureUnit.fahrenheit.format(100), "212°")
    }

    func testToggledSwitchesBetweenUnits() {
        XCTAssertEqual(TemperatureUnit.celsius.toggled, .fahrenheit)
        XCTAssertEqual(TemperatureUnit.fahrenheit.toggled, .celsius)
    }
}
