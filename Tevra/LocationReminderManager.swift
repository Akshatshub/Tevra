import CoreLocation
import Foundation
import UserNotifications

@MainActor
final class LocationReminderManager: NSObject, ObservableObject {
    @Published var authorizationText = "Location permission not requested"
    @Published var notificationText = "Notifications not requested"

    private let manager = CLLocationManager()
    private var monitoredTaskIDs = Set<String>()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        refreshAuthorizationText()
    }

    func requestLocationPermission() {
        manager.requestWhenInUseAuthorization()
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] granted, _ in
            Task { @MainActor in
                self?.notificationText = granted ? "Notifications enabled" : "Notifications disabled"
            }
        }
    }

    func configureRegions(for tasks: [TaskItem]) {
        guard CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) else {
            authorizationText = "Region monitoring is unavailable"
            return
        }

        let desiredTasks = tasks.filter { !$0.isDone && $0.place != nil }
        let desiredIDs = Set(desiredTasks.map { $0.id.uuidString })

        for region in manager.monitoredRegions where !desiredIDs.contains(region.identifier) {
            manager.stopMonitoring(for: region)
            monitoredTaskIDs.remove(region.identifier)
        }

        guard manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways else {
            refreshAuthorizationText()
            return
        }

        for task in desiredTasks {
            guard
                let place = task.place,
                !monitoredTaskIDs.contains(task.id.uuidString)
            else {
                continue
            }

            let region = CLCircularRegion(center: place.coordinate, radius: min(max(place.radius, 100), 1000), identifier: task.id.uuidString)
            region.notifyOnEntry = true
            region.notifyOnExit = false
            manager.startMonitoring(for: region)
            monitoredTaskIDs.insert(task.id.uuidString)
        }
    }

    private func sendNotification(for region: CLRegion) {
        let content = UNMutableNotificationContent()
        content.title = "Tevra reminder"
        content.body = "You are near a saved task location. Open Tevra to see what is most important now."
        content.sound = .default

        let request = UNNotificationRequest(identifier: "tevra.region.\(region.identifier)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }

    private func refreshAuthorizationText() {
        switch manager.authorizationStatus {
        case .notDetermined:
            authorizationText = "Location permission not requested"
        case .restricted, .denied:
            authorizationText = "Location disabled"
        case .authorizedAlways:
            authorizationText = "Location always enabled"
        case .authorizedWhenInUse:
            authorizationText = "Location enabled while using app"
        @unknown default:
            authorizationText = "Location status unknown"
        }
    }
}

extension LocationReminderManager: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            self.refreshAuthorizationText()
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        Task { @MainActor in
            self.sendNotification(for: region)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        Task { @MainActor in
            self.authorizationText = "Monitoring failed: \(error.localizedDescription)"
        }
    }
}
