import Foundation

struct PriorityResult: Equatable {
    var score: Int
    var label: String
    var reason: String
}

enum PriorityEngine {
    static func result(for task: TaskItem, now: Date = Date()) -> PriorityResult {
        var score = 20
        var reasons: [String] = []

        if let dueDate = task.dueDate {
            let hours = dueDate.timeIntervalSince(now) / 3600
            switch hours {
            case ...0:
                score += 50
                reasons.append("overdue")
            case 0..<6:
                score += 42
                reasons.append("due very soon")
            case 6..<24:
                score += 32
                reasons.append("due today")
            case 24..<72:
                score += 20
                reasons.append("coming up")
            default:
                score += 8
            }
        } else {
            reasons.append("flexible")
        }

        switch task.energy {
        case .low:
            score += 8
        case .medium:
            score += 14
        case .high:
            score += 18
            reasons.append("high focus")
        }

        if task.estimatedMinutes <= 15 {
            score += 14
            reasons.append("quick win")
        } else if task.estimatedMinutes <= 45 {
            score += 10
        } else {
            score += 4
            reasons.append("needs a block")
        }

        if task.place != nil {
            score += 12
            reasons.append("location aware")
        }

        let ageHours = now.timeIntervalSince(task.createdAt) / 3600
        score += min(Int(ageHours / 12), 10)

        let clamped = min(max(score, 0), 100)
        let label: String
        switch clamped {
        case 80...100:
            label = "Do first"
        case 60..<80:
            label = "High"
        case 40..<60:
            label = "Medium"
        default:
            label = "Low"
        }

        let reason = reasons.prefix(3).joined(separator: ", ").capitalized
        return PriorityResult(score: clamped, label: label, reason: reason.isEmpty ? "Balanced priority" : reason)
    }

    static func sort(_ tasks: [TaskItem]) -> [TaskItem] {
        tasks.sorted { lhs, rhs in
            if lhs.isDone != rhs.isDone {
                return !lhs.isDone
            }
            let left = result(for: lhs).score
            let right = result(for: rhs).score
            if left != right {
                return left > right
            }
            return (lhs.dueDate ?? .distantFuture) < (rhs.dueDate ?? .distantFuture)
        }
    }
}
