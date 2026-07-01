import Foundation

/// A single task the user wants scheduled today.
struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    /// Estimated duration in minutes.
    var durationMinutes: Int
    /// If set, this task is pinned to start at this exact time of day (fixed appointment).
    var fixedStartMinutesFromMidnight: Int?
    var isDone: Bool = false

    var durationLabel: String {
        if durationMinutes < 60 { return "\(durationMinutes) min" }
        let h = durationMinutes / 60
        let m = durationMinutes % 60
        return m == 0 ? "\(h)h" : "\(h)h \(m)m"
    }
}

/// A scheduled block on the timeline — either a task block or a fixed appointment.
struct ScheduleBlock: Identifiable, Equatable {
    var id: UUID
    var title: String
    var startMinutes: Int   // minutes from midnight
    var endMinutes: Int     // minutes from midnight
    var isFixed: Bool
    var isDone: Bool

    var startLabel: String { Self.label(for: startMinutes) }
    var endLabel: String { Self.label(for: endMinutes) }

    static func label(for minutesFromMidnight: Int) -> String {
        let m = ((minutesFromMidnight % 1440) + 1440) % 1440
        let h24 = m / 60
        let mm = m % 60
        let period = h24 < 12 ? "AM" : "PM"
        var h12 = h24 % 12
        if h12 == 0 { h12 = 12 }
        return String(format: "%d:%02d %@", h12, mm, period)
    }
}

/// Daily reusable template of tasks (Pro feature).
struct DailyTemplate: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var tasks: [TaskItem]
}
