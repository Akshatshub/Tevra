import SwiftUI

struct AddTaskView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var taskStore: TaskStore

    @State private var title = ""
    @State private var notes = ""
    @State private var category: TaskCategory = .focus
    @State private var energy: TaskEnergy = .medium
    @State private var estimatedMinutes = 25.0
    @State private var hasDueDate = true
    @State private var dueDate = Date().addingTimeInterval(3600 * 4)
    @State private var hasPlace = false
    @State private var selectedPlace: TaskPlace?
    @State private var showingPlacePicker = false
    @State private var radius = 250.0

    var body: some View {
        NavigationStack {
            Form {
                Section("Task") {
                    TextField("Title", text: $title)
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(2...4)

                    Picker("Category", selection: $category) {
                        ForEach(TaskCategory.allCases) { category in
                            Text(category.rawValue).tag(category)
                        }
                    }

                    Picker("Energy", selection: $energy) {
                        ForEach(TaskEnergy.allCases) { energy in
                            Text(energy.rawValue).tag(energy)
                        }
                    }

                    Stepper("Estimate: \(Int(estimatedMinutes)) min", value: $estimatedMinutes, in: 5...180, step: 5)
                }

                Section("Timing") {
                    Toggle("Set due date", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("Due", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    }
                }

                Section("Geo reminder") {
                    Toggle("Trigger near a place", isOn: $hasPlace)
                    if hasPlace {
                        Button {
                            showingPlacePicker = true
                        } label: {
                            HStack {
                                Label(selectedPlace?.name ?? "Choose from Maps", systemImage: "map")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                            }
                        }

                        if let selectedPlace {
                            Label("Selected: \(selectedPlace.name)", systemImage: "mappin.and.ellipse")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }

                        Stepper("Radius: \(Int(radius)) m", value: $radius, in: 100...1000, step: 50)
                    }
                }
            }
            .navigationTitle("New task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .sheet(isPresented: $showingPlacePicker) {
                MapPlacePicker(selectedPlace: $selectedPlace, radius: radius)
            }
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        let place: TaskPlace?
        if hasPlace, var selectedPlace {
            selectedPlace.radius = radius
            place = selectedPlace
        } else {
            place = nil
        }

        taskStore.add(
            TaskItem(
                title: cleanTitle,
                notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
                category: category,
                energy: energy,
                estimatedMinutes: Int(estimatedMinutes),
                dueDate: hasDueDate ? dueDate : nil,
                place: place
            )
        )

        dismiss()
    }
}

#Preview {
    AddTaskView()
        .environmentObject(TaskStore())
}
