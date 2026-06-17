import SwiftUI

@main
struct TevraApp: App {
    @StateObject private var taskStore = TaskStore()
    @StateObject private var locationManager = LocationReminderManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(taskStore)
                .environmentObject(locationManager)
                .onAppear {
                    locationManager.requestNotificationPermission()
                    locationManager.configureRegions(for: taskStore.tasks)
                }
                .onChange(of: taskStore.tasks) { _, tasks in
                    locationManager.configureRegions(for: tasks)
                }
        }
    }
}
