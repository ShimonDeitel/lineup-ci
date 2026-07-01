import SwiftUI

struct ScheduleView: View {
    @EnvironmentObject var appModel: AppModel
    @EnvironmentObject var store: Store
    @State private var showPaywall = false
    @State private var showSaveTemplate = false
    @State private var templateName = ""

    var body: some View {
        ZStack {
            LineupBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    summaryCard
                    ForEach(appModel.schedule) { block in
                        BlockRow(block: block)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Today's Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    if store.isPro {
                        showSaveTemplate = true
                    } else {
                        showPaywall = true
                    }
                } label: {
                    Image(systemName: "square.and.arrow.down")
                }
                .accessibilityIdentifier("save-template-button")
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
        .alert("Save as Template", isPresented: $showSaveTemplate) {
            TextField("Template name", text: $templateName)
            Button("Save") {
                appModel.saveCurrentAsTemplate(name: templateName)
                templateName = ""
            }
            Button("Cancel", role: .cancel) { templateName = "" }
        } message: {
            Text("Reuse this exact task list on any future day.")
        }
        .tint(Color.lineupAccent)
    }

    private var summaryCard: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Starts").font(.caption).foregroundStyle(.secondary)
                Text(ScheduleBlock.label(for: appModel.dayStartMinutes)).font(.title3.weight(.semibold))
            }
            Divider().frame(height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text("Finishes").font(.caption).foregroundStyle(.secondary)
                Text(appModel.finishLabel).font(.title3.weight(.semibold))
            }
            Divider().frame(height: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text("Blocks").font(.caption).foregroundStyle(.secondary)
                Text("\(appModel.schedule.count)").font(.title3.weight(.semibold))
            }
            Spacer()
        }
        .lineupCard()
    }
}

struct BlockRow: View {
    @EnvironmentObject var appModel: AppModel
    let block: ScheduleBlock

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .trailing, spacing: 2) {
                Text(block.startLabel).font(.caption.weight(.semibold))
                Text(block.endLabel).font(.caption2).foregroundStyle(.secondary)
            }
            .frame(width: 68, alignment: .trailing)

            Rectangle()
                .fill(block.isFixed ? Color.primary.opacity(0.25) : Color.lineupAccent)
                .frame(width: 3)
                .clipShape(Capsule())

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    if block.isFixed {
                        Image(systemName: "pin.fill").font(.caption2).foregroundStyle(.secondary)
                    }
                    Text(block.title)
                        .font(.body.weight(.medium))
                        .strikethrough(block.isDone)
                }
                Text("\(block.endMinutes - block.startMinutes) min")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 6)
    }
}
