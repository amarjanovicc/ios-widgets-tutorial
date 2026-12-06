import XCTest
@testable import WidgetDemo

final class SharedStoreTests: XCTestCase {
    private var suiteName = ""
    private var defaults: UserDefaults!

    override func setUp() {
        super.setUp()
        suiteName = "tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testSelectedCityDefaultsToFirstCity() {
        XCTAssertEqual(SharedStore(defaults: defaults).selectedCity, CityCatalog.defaultCity)
    }

    func testSelectedCityIsPersisted() {
        SharedStore(defaults: defaults).selectedCity = CityCatalog.all[3]

        XCTAssertEqual(SharedStore(defaults: defaults).selectedCity, CityCatalog.all[3])
    }

    func testUnknownStoredCityFallsBackToDefault() {
        defaults.set("nepoznato", forKey: "selectedCityID")

        XCTAssertEqual(SharedStore(defaults: defaults).selectedCity, CityCatalog.defaultCity)
    }

    func testWeeklySummaryIsNilByDefaultAndPersisted() {
        XCTAssertNil(SharedStore(defaults: defaults).weeklySummary)

        let summary = WeeklySummary(cityID: "varazdin", minimum: -1, maximum: 15, downloadedAt: Date(timeIntervalSince1970: 10))
        SharedStore(defaults: defaults).weeklySummary = summary

        XCTAssertEqual(SharedStore(defaults: defaults).weeklySummary, summary)
    }

    func testWeeklySummaryForCityReturnsOnlyMatchingCity() {
        let store = SharedStore(defaults: defaults)
        store.weeklySummary = WeeklySummary(cityID: "varazdin", minimum: 0, maximum: 1, downloadedAt: .now)

        XCTAssertNotNil(store.weeklySummary(for: CityCatalog.all[0]))
        XCTAssertNil(store.weeklySummary(for: CityCatalog.all[1]))
    }

    func testTemperatureUnitDefaultsToCelsiusAndIsPersisted() {
        XCTAssertEqual(SharedStore(defaults: defaults).temperatureUnit, .celsius)

        SharedStore(defaults: defaults).temperatureUnit = .fahrenheit

        XCTAssertEqual(SharedStore(defaults: defaults).temperatureUnit, .fahrenheit)
    }
}
