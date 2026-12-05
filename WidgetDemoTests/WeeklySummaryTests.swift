import XCTest
@testable import WidgetDemo

final class WeeklySummaryTests: XCTestCase {
    private let downloadedAt = Date(timeIntervalSince1970: 1_000)

    func testJSONGivesLowestMinimumAndHighestMaximum() throws {
        let json = """
        {"daily": {
            "temperature_2m_max": [8.5, 15.0, 6.0],
            "temperature_2m_min": [1.5, -0.5, 2.0]
        }}
        """

        let summary = try WeeklySummary(json: Data(json.utf8), cityID: "varazdin", downloadedAt: downloadedAt)

        XCTAssertEqual(summary.cityID, "varazdin")
        XCTAssertEqual(summary.minimum, -0.5)
        XCTAssertEqual(summary.maximum, 15.0)
        XCTAssertEqual(summary.downloadedAt, downloadedAt)
    }

    func testJSONWithoutDaysThrows() {
        let json = #"{"daily": {"temperature_2m_max": [], "temperature_2m_min": []}}"#

        XCTAssertThrowsError(try WeeklySummary(json: Data(json.utf8), cityID: "varazdin", downloadedAt: downloadedAt))
    }

    func testInvalidJSONThrows() {
        XCTAssertThrowsError(try WeeklySummary(json: Data("nije json".utf8), cityID: "varazdin", downloadedAt: downloadedAt))
    }
}
