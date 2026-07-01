import SwiftUI

struct AddTaskView: View {
    @EnvironmentObject var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var durationMinutes = 30
    @State private var isFixedTime = false
    @State private var fixedTime = Date()

    private let durationOptions = [15, 20, 30, 45, 60, 90, 120]

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("e.g. Write report", text: $title)
                        .accessibilityIdentifier("task-title-field")
                }
                Section("Estimated time") {
                    Picker("Duration", selection: $durationMinutes) {
                        ForEach(durationOptions, id: \.self) { m in
                            Text(m < 60 ? "\(m) min" : "\(m / 60)h\(m % 60 == 0 ? "" : " \(m % 60)m")")
                                .tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section {
                    Toggle("Fixed time (appointment)", isOn: $isFixedTime)
                    if isFixedTime {
                        DatePicker("Starts at", selection: $fixedTime, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    Text("Fixed tasks stay pinned to that clock time. Everything else flows around them.")
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        appModel.addTask(
                            title: title,
                            durationMinutes: durationMinutes,
                            fixedStart: isFixedTime ? HomeView.minutes(from: fixedTime) : nil
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("confirm-add-task")
                }
            }
        }
        .tint(Color.lineupAccent)
    }
}
