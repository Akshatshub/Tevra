import Foundation

@MainActor
final class TaskStore: ObservableObject {
    @Published private(set) var tasks: [TaskItem] = [] {
        didSet { save() }
    }

    private let storageKey = "tevra.tasks.v1"

    init() {
        load()
        if tasks.isEmpty {
            seedSampleTasks()
        }
    }

    var prioritizedTasks: [TaskItem] {
        PriorityEngine.sort(tasks)
    }

    var openTasks: [TaskItem] {
        tasks.filter { !$0.isDone }
    }

    func add(_ task: TaskItem) {
        tasks.append(task)
    }

    func toggle(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isDone.toggle()
    }

    func delete(at offsets: IndexSet) {
        let sorted = prioritizedTasks
        let ids = offsets.map { sorted[$0].id }
        tasks.removeAll { ids.contains($0.id) }
    }

    func update(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
    }

    private func load() {
        guard
            let data = UserDefaults.standard.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode([TaskItem].self, from: data)
        else {
            return
        }
        tasks = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func seedSampleTasks() {
        let calendar = Calendar.current
        tasks = [
            TaskItem(
                title: "Plan tomorrow's focus blocks",
                notes: "Let Tevra rank the work before the day starts.",
                category: .focus,
                energy: .medium,
                estimatedMinutes: 20,
                dueDate: calendar.date(byAdding: .hour, value: 5, to: Date())
            ),
            TaskItem(
                title: "Pick up essentials near campus",
                notes: "Geo reminder triggers when you are close.",
                category: .errands,
                energy: .low,
                estimatedMinutes: 15,
                dueDate: calendar.date(byAdding: .day, value: 1, to: Date()),
                place: TaskPlace(name: "Campus gate", latitude: 28.6139, longitude: 77.2090, radius: 250)
            ),
            TaskItem(
                title: "Deep work on prototype report",
                notes: "High-energy work should float upward.",
                category: .study,
                energy: .high,
                estimatedMinutes: 60,
                dueDate: calendar.date(byAdding: .day, value: 2, to: Date())
            )
        ]
    }
}
