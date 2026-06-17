import CoreLocation
import Foundation

enum TaskEnergy: String, CaseIterable, Codable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var id: String { rawValue }
}

enum TaskCategory: String, CaseIterable, Codable, Identifiable {
    case focus = "Focus"
    case errands = "Errands"
    case calls = "Calls"
    case study = "Study"
    case personal = "Personal"

    var id: String { rawValue }
}

struct TaskPlace: Codable, Equatable {
    var name: String
    var latitude: Double
    var longitude: Double
    var radius: Double

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct TaskItem: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var notes: String
    var category: TaskCategory
    var energy: TaskEnergy
    var estimatedMinutes: Int
    var createdAt: Date
    var dueDate: Date?
    var place: TaskPlace?
    var isDone: Bool

    init(
        id: UUID = UUID(),
        title: String,
        notes: String = "",
        category: TaskCategory = .focus,
        energy: TaskEnergy = .medium,
        estimatedMinutes: Int = 25,
        createdAt: Date = Date(),
        dueDate: Date? = nil,
        place: TaskPlace? = nil,
        isDone: Bool = false
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.category = category
        self.energy = energy
        self.estimatedMinutes = estimatedMinutes
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.place = place
        self.isDone = isDone
    }
}
