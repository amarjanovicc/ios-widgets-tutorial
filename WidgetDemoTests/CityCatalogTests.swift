import XCTest
@testable import WidgetDemo

final class CityCatalogTests: XCTestCase {
    func testCityAfterReturnsNextCity() {
        XCTAssertEqual(CityCatalog.city(after: CityCatalog.all[0]), CityCatalog.all[1])
    }

    func testCityAfterLastCityWrapsToFirst() {
        let last = CityCatalog.all[CityCatalog.all.count - 1]

        XCTAssertEqual(CityCatalog.city(after: last), CityCatalog.all[0])
    }

    func testCityWithKnownIDIsFound() {
        XCTAssertEqual(CityCatalog.city(withID: "split"), CityCatalog.all[3])
    }

    func testCityWithUnknownIDIsNil() {
        XCTAssertNil(CityCatalog.city(withID: "nepoznato"))
    }
}
