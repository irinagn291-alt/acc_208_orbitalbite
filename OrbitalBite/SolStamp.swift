import Foundation

enum SolStamp {
    private static var calendar: Calendar { Calendar.current }

    static func key(for date: Date) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    static func start(of date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    static func isFutureDay(_ date: Date) -> Bool {
        start(of: date) > start(of: Date())
    }

    static func shortLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "EEE d"
        return f.string(from: date)
    }

    static func longLabel(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US")
        f.setLocalizedDateFormatFromTemplate("MMMEd")
        return f.string(from: date)
    }

    static func upcomingDays(_ count: Int) -> [Date] {
        (0..<count).compactMap { calendar.date(byAdding: .day, value: $0, to: start(of: Date())) }
    }

    static func trailingDays(_ count: Int) -> [Date] {
        (0..<count).compactMap { calendar.date(byAdding: .day, value: -($0), to: start(of: Date())) }.reversed()
    }
}
