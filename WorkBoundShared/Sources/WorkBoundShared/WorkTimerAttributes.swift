import ActivityKit
import Foundation

public struct WorkTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var startDate: Date
        public var endDate: Date
        public var isOvertime: Bool

        public init(startDate: Date, endDate: Date, isOvertime: Bool) {
            self.startDate = startDate
            self.endDate = endDate
            self.isOvertime = isOvertime
        }
    }

    public var workplaceName: String?

    public init(workplaceName: String?) {
        self.workplaceName = workplaceName
    }
}
