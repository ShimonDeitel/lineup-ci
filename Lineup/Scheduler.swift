import Foundation

/// Deterministic time-blocking scheduler.
///
/// This is the real product: given a start time, a buffer between tasks, and a list of
/// tasks (some pinned to a fixed clock time), it produces a sequential, non-overlapping
/// timeline for the day. No network call, no LLM — a plain greedy/sequential algorithm.
///
/// Algorithm:
/// 1. Split tasks into fixed (pinned to a clock time) and flexible.
/// 2. Sort fixed tasks by their pinned start time; these act as anchors that flexible
///    tasks must flow around.
/// 3. Walk the day from `dayStartMinutes` forward. At each point, place the next flexible
///    task starting at the current cursor. If the flexible task's block would run into
///    (or past) the next fixed anchor, flexible tasks are pushed after that anchor instead
///    (fixed tasks never move).
/// 4. A buffer (in minutes) is inserted between every block to leave breathing room.
struct Scheduler {
    var dayStartMinutes: Int      // e.g. 9:00 AM -> 540
    var bufferMinutes: Int = 10

    /// Produces an ordered, non-overlapping list of schedule blocks.
    func buildSchedule(tasks: [TaskItem]) -> [ScheduleBlock] {
        let pending = tasks.filter { !$0.isDone }

        let fixed = pending
            .filter { $0.fixedStartMinutesFromMidnight != nil }
            .sorted { $0.fixedStartMinutesFromMidnight! < $1.fixedStartMinutesFromMidnight! }

        var flexible = pending.filter { $0.fixedStartMinutesFromMidnight == nil }
        // Stable order: keep the user's original list order for flexible tasks.
        flexible.sort { a, b in
            (pending.firstIndex(of: a) ?? 0) < (pending.firstIndex(of: b) ?? 0)
        }

        var blocks: [ScheduleBlock] = []
        var cursor = dayStartMinutes
        var flexIndex = 0
        var fixedIndex = 0

        // Merge-walk: at each step, decide whether the next fixed anchor or the next
        // flexible task should be placed, based on which comes first without violating
        // the fixed anchor's pinned time.
        while flexIndex < flexible.count || fixedIndex < fixed.count {
            let nextFixed = fixedIndex < fixed.count ? fixed[fixedIndex] : nil

            if let nf = nextFixed, let fixedStart = nf.fixedStartMinutesFromMidnight,
               cursor + (flexIndex < flexible.count ? 0 : 0) >= fixedStart || flexIndex >= flexible.count {
                // Either we've caught up to (or passed) the fixed task's start, or there's
                // no more flexible work to interleave — place the fixed task now.
                let start = max(cursor, fixedStart)
                let end = start + nf.durationMinutes
                blocks.append(ScheduleBlock(id: nf.id, title: nf.title, startMinutes: fixedStart,
                                             endMinutes: fixedStart + nf.durationMinutes,
                                             isFixed: true, isDone: nf.isDone))
                cursor = max(end, fixedStart + nf.durationMinutes) + bufferMinutes
                fixedIndex += 1
                continue
            }

            if flexIndex < flexible.count {
                let task = flexible[flexIndex]
                var start = cursor
                var end = start + task.durationMinutes

                // If placing this flexible task would collide with the next fixed anchor,
                // push it to start right after that anchor instead (fixed tasks win).
                if let nf = nextFixed, let fixedStart = nf.fixedStartMinutesFromMidnight,
                   end > fixedStart {
                    start = fixedStart + nf.durationMinutes + bufferMinutes
                    end = start + task.durationMinutes
                }

                blocks.append(ScheduleBlock(id: task.id, title: task.title, startMinutes: start,
                                             endMinutes: end, isFixed: false, isDone: task.isDone))
                cursor = end + bufferMinutes
                flexIndex += 1
                continue
            }
        }

        return blocks.sorted { $0.startMinutes < $1.startMinutes }
    }

    /// Total scheduled minutes across all blocks (for a quick day-load summary).
    func totalMinutes(for tasks: [TaskItem]) -> Int {
        tasks.filter { !$0.isDone }.reduce(0) { $0 + $1.durationMinutes }
    }

    /// The clock time the day's schedule finishes, formatted.
    func finishLabel(blocks: [ScheduleBlock]) -> String {
        guard let last = blocks.max(by: { $0.endMinutes < $1.endMinutes }) else { return "--" }
        return ScheduleBlock.label(for: last.endMinutes)
    }
}
