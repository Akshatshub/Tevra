import SwiftUI

struct TaskRowView: View {
    var task: TaskItem
    var onToggle: () -> Void

    private var priority: PriorityResult {
        PriorityEngine.result(for: task)
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isDone ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline) {
                    Text(task.title)
                        .font(.headline)
                        .strikethrough(task.isDone)
                        .foregroundStyle(task.isDone ? .secondary : .primary)
                    Spacer()
                    Text("\(priority.score)")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.teal)
                }

                if !task.notes.isEmpty {
                    Text(task.notes)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    Label(priority.label, systemImage: "sparkles")
                    Label("\(task.estimatedMinutes)m", systemImage: "clock")
                    Label(task.energy.rawValue, systemImage: "battery.75percent")
                }
                .font(.caption)
                .foregroundStyle(.secondary)

                Text(priority.reason)
                    .font(.caption)
                    .foregroundStyle(.teal)

                if let place = task.place {
                    Label("\(place.name) within \(Int(place.radius))m", systemImage: "location.fill")
                        .font(.caption)
                        .foregroundStyle(.indigo)
                }
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    TaskRowView(
        task: TaskItem(
            title: "Review weekly priorities",
            notes: "Use the Tevra score to pick the order.",
            category: .focus,
            energy: .high,
            estimatedMinutes: 30,
            dueDate: Date().addingTimeInterval(3600),
            place: TaskPlace(name: "Library", latitude: 28.61, longitude: 77.20, radius: 200)
        ),
        onToggle: {}
    )
    .padding()
}
