import AppKit
import UserNotifications

/// NSApplicationDelegate that bootstraps the notification center and starts the main flow.
/// Conforms to UNUserNotificationCenterDelegate directly — no separate delegate object needed.
final class AppDelegate: NSObject, NSApplicationDelegate, UNUserNotificationCenterDelegate {

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide from Dock — this is a headless CLI tool
        NSApp.setActivationPolicy(.accessory)

        // Register self as delegate before any callbacks fire
        UNUserNotificationCenter.current().delegate = self

        // Start the main async flow
        Task { await MainFlow.run() }
    }

    // MARK: - UNUserNotificationCenterDelegate

    /// Called when the app is in the foreground and a notification arrives.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void
    ) {
        if #available(macOS 11.0, *) {
            completionHandler([.banner, .sound, .badge])
        } else {
            completionHandler([.alert, .sound, .badge])
        }
    }

    /// Called when the user interacts with a notification.
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping @Sendable () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo

        if let urlString = userInfo["openURL"] as? String,
           let url = URL(string: urlString) {
            NSWorkspace.shared.open(url)
        }

        completionHandler()
        exit(0)
    }
}
