import SwiftUI

enum TevraTab {
    case home
    case tasks
}

struct ContentView: View {
    @EnvironmentObject private var taskStore: TaskStore
    @EnvironmentObject private var locationManager: LocationReminderManager
    @State private var selectedTab: TevraTab = .home
    @State private var showingAddTask = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Group {
                    switch selectedTab {
                    case .home:
                        HomeView(showingAddTask: $showingAddTask)
                    case .tasks:
                        TasksView()
                    }
                }
                .padding(.bottom, 92)

                GlassTabBar(selectedTab: $selectedTab) {
                    showingAddTask = true
                }
            }
            .navigationTitle(selectedTab == .home ? "Tevra" : "Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        locationManager.requestLocationPermission()
                    } label: {
                        Label("Location", systemImage: "location.circle")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddTask = true
                    } label: {
                        Label("Add task", systemImage: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showingAddTask) {
                AddTaskView()
            }
        }
    }
}

private struct HomeView: View {
    @EnvironmentObject private var taskStore: TaskStore
    @EnvironmentObject private var locationManager: LocationReminderManager
    @Binding var showingAddTask: Bool

    private var completedCount: Int {
        taskStore.tasks.filter(\.isDone).count
    }

    private var topTasks: [TaskItem] {
        Array(taskStore.prioritizedTasks.prefix(3))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                DashboardHeader(
                    openCount: taskStore.openTasks.count,
                    completedCount: completedCount,
                    locationStatus: locationManager.authorizationText
                )

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Next up")
                            .font(.headline)
                        Spacer()
                        Button {
                            showingAddTask = true
                        } label: {
                            Label("Create", systemImage: "plus")
                        }
                        .font(.subheadline.weight(.semibold))
                    }

                    ForEach(topTasks) { task in
                        TaskCardView(task: task)
                    }
                }

                VStack(alignment: .leading, spacing: 10) {
                    Text("Smart signals")
                        .font(.headline)

                    SignalRow(icon: "sparkles", title: "AI priority", detail: "Tasks are ranked by urgency, effort, energy, age, and place.")
                    SignalRow(icon: "mappin.and.ellipse", title: "Geo reminders", detail: "Save a place and Tevra can remind you when you arrive nearby.")
                    SignalRow(icon: "clock.badge.checkmark", title: "Less manual updating", detail: "Quick estimates help Tevra surface realistic next actions.")
                }
                .padding(16)
                .background(.thinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .padding(16)
        }
        .background(Color(.systemGroupedBackground))
    }
}

private struct TasksView: View {
    @EnvironmentObject private var taskStore: TaskStore

    var body: some View {
        List {
            Section("AI prioritised tasks") {
                ForEach(taskStore.prioritizedTasks) { task in
                    TaskRowView(task: task) {
                        taskStore.toggle(task)
                    }
                }
                .onDelete(perform: taskStore.delete)
            }
        }
        .listStyle(.insetGrouped)
    }
}

private struct GlassTabBar: View {
    @Binding var selectedTab: TevraTab
    var onCreate: () -> Void

    var body: some View {
        HStack(spacing: 18) {
            TabBarButton(title: "Home", icon: "house.fill", isSelected: selectedTab == .home) {
                selectedTab = .home
            }

            Button(action: onCreate) {
                VStack(spacing: 5) {
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .bold))
                    Text("Create")
                        .font(.caption2.weight(.semibold))
                }
                .foregroundStyle(.white)
                .frame(width: 76, height: 64)
                .background(
                    LinearGradient(colors: [.teal, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: .teal.opacity(0.35), radius: 12, y: 8)
            }
            .buttonStyle(.plain)
            .offset(y: 0)

            TabBarButton(title: "Tasks", icon: "checklist", isSelected: selectedTab == .tasks) {
                selectedTab = .tasks
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 10)
        .padding(.bottom, 16)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .stroke(.white.opacity(0.28), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.12), radius: 20, y: 10)
        .padding(.horizontal, 22)
        .padding(.bottom, 8)
    }
}

private struct TabBarButton: View {
    var title: String
    var icon: String
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 21, weight: .semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundStyle(isSelected ? .teal : .secondary)
            .frame(width: 82, height: 52)
            .background(isSelected ? Color.teal.opacity(0.12) : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

private struct DashboardHeader: View {
    var openCount: Int
    var completedCount: Int
    var locationStatus: String

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Today")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("Your next best move")
                        .font(.title2.weight(.semibold))
                }

                Spacer()

                Image(systemName: "bolt.circle.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(.teal)
            }

            HStack(spacing: 12) {
                StatPill(title: "Open", value: "\(openCount)", color: .teal)
                StatPill(title: "Done", value: "\(completedCount)", color: .indigo)
            }

            Label(locationStatus, systemImage: "mappin.and.ellipse")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color.teal.opacity(0.18), Color.indigo.opacity(0.12)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

private struct TaskCardView: View {
    var task: TaskItem

    private var priority: PriorityResult {
        PriorityEngine.result(for: task)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(task.title)
                    .font(.headline)
                Spacer()
                Text("\(priority.score)")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.teal)
            }

            Text(priority.reason)
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Label(priority.label, systemImage: "sparkles")
                Label("\(task.estimatedMinutes)m", systemImage: "clock")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

private struct SignalRow: View {
    var icon: String
    var title: String
    var detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.teal)
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct StatPill: View {
    var title: String
    var value: String
    var color: Color

    var body: some View {
        HStack(spacing: 8) {
            Text(value)
                .font(.headline)
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.13))
        .clipShape(Capsule())
    }
}

#Preview {
    ContentView()
        .environmentObject(TaskStore())
        .environmentObject(LocationReminderManager())
}
