import Foundation

public struct WorkSession: Codable, Equatable, Sendable {
    public let id: UUID
    public let startDate: Date
    public let plannedEndDate: Date
    public let source: SessionSource
    public var endDate: Date?

    public enum SessionSource: String, Codable, Sendable {
        case automatic
        case manual
    }

    public init(id: UUID, startDate: Date, plannedEndDate: Date, source: SessionSource, endDate: Date?) {
        self.id = id
        self.startDate = startDate
        self.plannedEndDate = plannedEndDate
        self.source = source
        self.endDate = endDate
    }
}
