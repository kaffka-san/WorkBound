import Foundation

public struct Workplace: Codable, Equatable, Sendable {
    public var latitude: Double
    public var longitude: Double
    public var radius: Double
    public var name: String?

    public init(latitude: Double, longitude: Double, radius: Double, name: String?) {
        self.latitude = latitude
        self.longitude = longitude
        self.radius = radius
        self.name = name
    }
}
