import Foundation

public struct AppState: Codable, Equatable, Sendable {
    public var workplace: Workplace?
    public var activeSession: WorkSession?

    public init(workplace: Workplace?, activeSession: WorkSession?) {
        self.workplace = workplace
        self.activeSession = activeSession
    }
}
