import SwiftUI

/// Shared soft pink palette for app + widgets + Live Activities.
public enum WorkBoundAppearance {
    public static let accent = Color(red: 0.98, green: 0.72, blue: 0.82)
    public static let accentDeep = Color(red: 0.82, green: 0.42, blue: 0.58)
    public static let backgroundTop = Color(red: 1.0, green: 0.97, blue: 0.98)
    public static let textSecondary = Color(red: 0.55, green: 0.42, blue: 0.48)
    public static let overtime = Color(red: 0.92, green: 0.48, blue: 0.58)

    /// Near-opaque surfaces for Live Activity / glass readability.
    public static let liveSurface = Color(red: 1.0, green: 0.96, blue: 0.98)
    public static let liveSurfaceStrong = Color(red: 0.99, green: 0.93, blue: 0.96)
    /// Dark text on light opaque chips (Liquid Glass safe).
    public static let liveTextPrimary = Color(red: 0.22, green: 0.14, blue: 0.20)
    public static let liveTextSecondary = Color(red: 0.38, green: 0.28, blue: 0.34)
    public static let liveOvertimeText = Color(red: 0.72, green: 0.18, blue: 0.32)
}
