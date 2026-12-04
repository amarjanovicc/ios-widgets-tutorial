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
}
