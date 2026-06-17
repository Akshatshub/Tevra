# Tevra

Tevra is a SwiftUI iOS prototype for time management with:

- AI-style local task prioritisation
- Glass-style bottom navigation with Home, Create, and Tasks
- Due dates, energy level, category, notes, and effort estimates
- Maps-based place search for geo-triggered reminders
- Core Location region monitoring
- Local notifications when entering a saved task area
- Persistent tasks using `UserDefaults`

## Run in Xcode

1. Open `Tevra.xcodeproj` in Xcode.
2. Select the `Tevra` scheme.
3. Choose an iPhone simulator or a connected iPhone.
4. Press Run.

For real device location reminders, set a development team in Xcode under:

`Tevra target > Signing & Capabilities > Team`

The app requests notification permission automatically. Tap the location button in the top-left toolbar to allow location access. When creating a geo reminder, use **Choose from Maps** to search for a place instead of manually entering latitude and longitude.

## Notes

The prioritisation engine is intentionally local and explainable for the prototype. It scores tasks from due date urgency, estimated effort, energy level, task age, and whether the task has a location reminder.
