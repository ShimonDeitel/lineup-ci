import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store

    @State private var showAddTask = false
    @State private var showSettings = false
    @State private var showSchedule = false
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                LineupBackground()
                VStack(spacing: 0) {
                    dayStartRow

                    if appModel.tasks.isEmpty {
                        emptyState
                    } else {
                        taskList
                    }

                    buildButton
                }
            }
            .navigationTitle("Lineup")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showAddTask = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .accessibilityIdentifier("add-task-button")
                }
            }
            .sheet(isPresented: $showAddTask) { AddTaskView() }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .navigationDestination(isPresented: $showSchedule) { ScheduleView() }
        }
        .tint(Color.lineupAccent)
    }

    private var dayStartRow: some View {
        HStack {
            Image(systemName: "sunrise")
                .foregroundStyle(Color.lineupAccent)
            Text("Start my day at")
                .font(.subheadline)
            Spacer()
            DatePicker("", selection: Binding(
                get: { Self.date(fromMinutes: appModel.dayStartMinutes) },
                set: { appModel.dayStartMinutes = Self.minutes(from: $0); appModel.persistDayStart() }
            ), displayedComponents: .hourAndMinute)
            .labelsHidden()
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "list.bullet.rectangle")
                .font(.system(size: 46, weight: .light))
                .foregroundStyle(.secondary)
            Text("No tasks yet")
                .font(.headline)
            Text("Add today's tasks with rough time estimates and Lineup will build your schedule.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                showAddTask = true
            } label: {
                Label("Add a Task", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: 220)
                    .padding(.vertical, 10)
            }
            .prominentButton()
            .padding(.top, 6)
            Spacer()
            Spacer()
        }
    }

    private var taskList: some View {
        List {
            ForEach(appModel.tasks) { task in
                TaskRow(task: task)
                    .swipeActions {
                        Button(role: .destructive) {
                            appModel.removeTask(task)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
            .onMove(perform: appModel.move)
        }
        .listStyle(.plain)
    }

    private var buildButton: some View {
        VStack(spacing: 8) {
            if !appModel.tasks.isEmpty {
                HStack {
                    Text("\(appModel.tasks.filter { !$0.isDone }.count) tasks")
                    Text("\u{00B7}")
                    Text(durationSummary)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Button {
                Haptics.tap()
                showSchedule = true
            } label: {
                Label("Build My Schedule", systemImage: "calendar.badge.clock")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .prominentButton()
            .padding(.horizontal)
            .disabled(appModel.tasks.filter { !$0.isDone }.isEmpty)
            .opacity(appModel.tasks.filter { !$0.isDone }.isEmpty ? 0.4 : 1)
        }
        .padding(.bottom, 10)
    }

    private var durationSummary: String {
        let mins = appModel.totalMinutes
        let h = mins / 60
        let m = mins % 60
        return m == 0 ? "\(h)h scheduled" : "\(h)h \(m)m scheduled"
    }

    static func date(fromMinutes minutes: Int) -> Date {
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        comps.hour = minutes / 60
        comps.minute = minutes % 60
        return Calendar.current.date(from: comps) ?? Date()
    }

    static func minutes(from date: Date) -> Int {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (comps.hour ?? 9) * 60 + (comps.minute ?? 0)
    }
}

struct TaskRow: View {
    @EnvironmentObject var appModel: AppModel
    let task: TaskItem

    var body: some View {
        HStack(spacing: 12) {
            Button {
                appModel.toggleDone(task)
            } label: {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isDone ? Color.lineupAccent : .secondary)
                    .font(.title3)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? .secondary : .primary)
                HStack(spacing: 6) {
                    Text(task.durationLabel)
                    if let fixed = task.fixedStartMinutesFromMidnight {
                        Text("\u{00B7}")
                        Label(ScheduleBlock.label(for: fixed), systemImage: "pin.fill")
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}
