import Foundation

struct WeeklySummary: Codable, Equatable {
    let cityID: String
    let minimum: Double
    let maximum: Double
    let downloadedAt: Date
}
