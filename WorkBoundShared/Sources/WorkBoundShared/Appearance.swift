import SwiftUI

/// TASK TIMER–inspired palette: lavender field, black & white UI, violet accents.
public enum WorkBoundAppearance {
    public static let lavender = Color(red: 0.89, green: 0.86, blue: 0.96)
    public static let lavenderDeep = Color(red: 0.82, green: 0.78, blue: 0.93)
    public static let purpleAccent = Color(red: 0.52, green: 0.38, blue: 0.82)
    public static let purpleBarLight = Color(red: 0.72, green: 0.65, blue: 0.94)
    public static let purpleBarDark = Color(red: 0.48, green: 0.38, blue: 0.72)

    public static let surfaceBlack = Color.black
    public static let surfaceWhite = Color.white

    /// Text on lavender backgrounds.
    public static let textOnLavender = Color.black
    public static let textMutedOnLavender = Color(red: 0.35, green: 0.35, blue: 0.38)

    /// Legacy names mapped to new system (widgets / shared).
    public static var accent: Color { purpleAccent }
    public static var accentDeep: Color { surfaceBlack }
    public static var backgroundTop: Color { lavender }
    public static var textSecondary: Color { textMutedOnLavender }
    public static var overtime: Color { Color(red: 0.95, green: 0.35, blue: 0.45) }

    // MARK: - Live Activity & glass-safe (also used on black surfaces)

    public static let liveBackground = Color.black
    public static let liveOnBlackPrimary = Color.white
    public static let liveOnBlackMuted = Color(white: 0.62)
    public static let liveSurface = Color.black
    public static let liveSurfaceStrong = Color.black
    public static let liveTextPrimary = Color.white
    public static let liveTextSecondary = Color(white: 0.65)
    public static let liveOvertimeText = Color(red: 1.0, green: 0.45, blue: 0.55)

    // MARK: - Live Activity (lock screen + Dynamic Island — lilac)

    public static let liveActivityBackground = lavenderDeep
    public static let liveActivityBackgroundSecondary = lavender
    public static let liveActivityPrimaryText = textOnLavender
    public static let liveActivityMutedText = textMutedOnLavender
}
