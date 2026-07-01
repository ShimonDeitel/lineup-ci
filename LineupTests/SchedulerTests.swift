import XCTest
@testable import Lineup

final class SchedulerTests: XCTestCase {
    func testSequentialFlexibleTasks() {
        let scheduler = Scheduler(dayStartMinutes: 9 * 60, bufferMinutes: 10)
        let tasks = [
            TaskItem(title: "Write report", durationMinutes: 45),
            TaskItem(title: "Gym", durationMinutes: 60)
        ]
        let blocks = scheduler.buildSchedule(tasks: tasks)
        XCTAssertEqual(blocks.count, 2)
        XCTAssertEqual(blocks[0].startMinutes, 540) // 9:00
        XCTAssertEqual(blocks[0].endMinutes, 585)   // 9:45
        XCTAssertEqual(blocks[1].startMinutes, 595) // 9:55 (buffer)
        XCTAssertEqual(blocks[1].endMinutes, 655)
    }

    func testFixedTaskAnchorsAndFlexibleFlowsAround() {
        let scheduler = Scheduler(dayStartMinutes: 9 * 60, bufferMinutes: 10)
        let tasks = [
            TaskItem(title: "Deep work", durationMinutes: 90),
            TaskItem(title: "Doctor appt", durationMinutes: 30, fixedStartMinutesFromMidnight: 10 * 60),
            TaskItem(title: "Email", durationMinutes: 20)
        ]
        let blocks = scheduler.buildSchedule(tasks: tasks)
        XCTAssertEqual(blocks.count, 3)
        // Fixed task must be exactly at its pinned time.
        let fixed = blocks.first { $0.isFixed }
        XCTAssertEqual(fixed?.startMinutes, 600)
        XCTAssertEqual(fixed?.endMinutes, 630)
        // No overlaps.
        let sorted = blocks.sorted { $0.startMinutes < $1.startMinutes }
        for i in 0..<(sorted.count - 1) {
            XCTAssertLessThanOrEqual(sorted[i].endMinutes, sorted[i+1].startMinutes)
        }
    }

    func testDoneTasksExcludedFromSchedule() {
        let scheduler = Scheduler(dayStartMinutes: 540, bufferMinutes: 10)
        var task = TaskItem(title: "Skip me", durationMinutes: 30)
        task.isDone = true
        let blocks = scheduler.buildSchedule(tasks: [task])
        XCTAssertTrue(blocks.isEmpty)
    }

    func testFinishLabelFormatting() {
        let scheduler = Scheduler(dayStartMinutes: 540, bufferMinutes: 10)
        let blocks = scheduler.buildSchedule(tasks: [TaskItem(title: "A", durationMinutes: 30)])
        XCTAssertEqual(scheduler.finishLabel(blocks: blocks), "9:30 AM")
    }
}
