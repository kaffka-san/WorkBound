import Foundation

/// Monday–Friday dates and labels for the ISO week containing `reference`.
public enum WeekdayWorkCalendar {
    /// Returns five entries: Monday … Friday of the week containing `reference`.
    public static func mondayThroughFriday(containing reference: Date, calendar: Calendar = .current) -> [(date: Date, weekdaySymbol: String)] {
        var cal = calendar
        cal.firstWeekday = 2 // Monday
        cal.minimumDaysInFirstWeek = 4

        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: reference)
        guard let weekStart = cal.date(from: comps) else { return [] }

        let formatter = DateFormatter()
        formatter.locale = cal.locale ?? Locale.current
        formatter.dateFormat = "EEE"

        return (0..<5).map { offset in
            let day = cal.date(byAdding: .day, value: offset, to: weekStart)!
            let sym = formatter.string(from: day).uppercased()
            return (day, sym)
        }
    }

    /// Monday … Sunday of the ISO week containing `reference`, with a single-letter weekday label (M / T / …).
    public static func mondayThroughSunday(containing reference: Date, calendar: Calendar = .current) -> [(date: Date, shortLabel: String)] {
        var cal = calendar
        cal.firstWeekday = 2
        cal.minimumDaysInFirstWeek = 4

        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: reference)
        guard let weekStart = cal.date(from: comps) else { return [] }

        let oneLetter = DateFormatter()
        oneLetter.locale = Locale(identifier: "en_US_POSIX")
        oneLetter.dateFormat = "EEEEE"

        return (0..<7).map { offset in
            let day = cal.date(byAdding: .day, value: offset, to: weekStart)!
            let label = oneLetter.string(from: day).uppercased()
            return (day, label)
        }
    }

    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        var cal = calendar
        cal.timeZone = .current
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return "\(c.year ?? 0)-\(c.month ?? 0)-\(c.day ?? 0)"
    }

    /// Inverse of `dayKey(for:)` for the same calendar.
    public static func date(fromDayKey key: String, calendar: Calendar = .current) -> Date? {
        let parts = key.split(separator: "-")
        guard parts.count == 3,
              let y = Int(parts[0]),
              let mo = Int(parts[1]),
              let d = Int(parts[2]) else { return nil }
        var c = DateComponents()
        c.year = y
        c.month = mo
        c.day = d
        return calendar.date(from: c)
    }
}
