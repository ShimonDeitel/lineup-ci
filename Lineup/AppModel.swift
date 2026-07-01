import Foundation
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    weak var store: Store?

    @Published var tasks: [TaskItem] = []
    @Published var dayStartMinutes: Int = 9 * 60  // 9:00 AM default
    @Published var bufferMinutes: Int = 10
    @Published var templates: [DailyTemplate] = []

    private let kTasks = "lineup.tasks"
    private let kDayStart = "lineup.dayStart"
    private let kBuffer = "lineup.buffer"
    private let kTemplates = "lineup.templates"

    init() {
        load()
    }

    // MARK: - Scheduling

    var scheduler: Scheduler {
        Scheduler(dayStartMinutes: dayStartMinutes, bufferMinutes: bufferMinutes)
    }

    var schedule: [ScheduleBlock] {
        scheduler.buildSchedule(tasks: tasks)
    }

    var totalMinutes: Int { scheduler.totalMinutes(for: tasks) }

    var finishLabel: String { scheduler.finishLabel(blocks: schedule) }

    // MARK: - Task management

    func addTask(title: String, durationMinutes: Int, fixedStart: Int?) {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let task = TaskItem(title: title, durationMinutes: max(5, durationMinutes),
                             fixedStartMinutesFromMidnight: fixedStart)
        tasks.append(task)
        save()
        Haptics.tap()
    }

    func removeTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func move(from source: IndexSet, to destination: Int) {
        tasks.move(fromOffsets: source, toOffset: destination)
        save()
    }

    func toggleDone(_ task: TaskItem) {
        guard let idx = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[idx].isDone.toggle()
        save()
    }

    func clearAll() {
        tasks.removeAll()
        save()
    }

    // MARK: - Templates (Pro)

    func saveCurrentAsTemplate(name: String) {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        let template = DailyTemplate(name: name, tasks: tasks)
        templates.append(template)
        save()
    }

    func applyTemplate(_ template: DailyTemplate) {
        tasks = template.tasks.map { var t = $0; t.id = UUID(); t.isDone = false; return t }
        save()
    }

    func deleteTemplate(_ template: DailyTemplate) {
        templates.removeAll { $0.id == template.id }
        save()
    }

    // MARK: - Persistence

    private func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: kTasks)
        }
        if let data = try? JSONEncoder().encode(templates) {
            UserDefaults.standard.set(data, forKey: kTemplates)
        }
        UserDefaults.standard.set(dayStartMinutes, forKey: kDayStart)
        UserDefaults.standard.set(bufferMinutes, forKey: kBuffer)
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: kTasks),
           let decoded = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = decoded
        }
        if let data = UserDefaults.standard.data(forKey: kTemplates),
           let decoded = try? JSONDecoder().decode([DailyTemplate].self, from: data) {
            templates = decoded
        }
        if UserDefaults.standard.object(forKey: kDayStart) != nil {
            dayStartMinutes = UserDefaults.standard.integer(forKey: kDayStart)
        }
        if UserDefaults.standard.object(forKey: kBuffer) != nil {
            bufferMinutes = UserDefaults.standard.integer(forKey: kBuffer)
        }
    }

    func persistDayStart() { save() }
}
