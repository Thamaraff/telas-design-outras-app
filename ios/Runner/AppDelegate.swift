import Flutter
import FirebaseMessaging
import UIKit
import UserNotifications

private func pushDebugLog(_ message: String) {
#if DEBUG
  print(message)
#endif
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, MessagingDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)
    UNUserNotificationCenter.current().delegate = self
    Messaging.messaging().delegate = self
    application.registerForRemoteNotifications()
    pushDebugLog("[Push][iOS] App launched and requested remote notification registration.")
    return result
  }

  override func application(
    _ application: UIApplication,
    didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
  ) {
    super.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
    Messaging.messaging().apnsToken = deviceToken
#if DEBUG
    Messaging.messaging().setAPNSToken(deviceToken, type: .sandbox)
    let apnsEnv = "sandbox"
#else
    Messaging.messaging().setAPNSToken(deviceToken, type: .prod)
    let apnsEnv = "production"
#endif
    let tokenParts = deviceToken.map { data in String(format: "%02.2hhx", data) }
    let token = tokenParts.joined()
    pushDebugLog("[Push][iOS] APNs device token: \(token)")
    pushDebugLog("[Push][iOS] APNs token assigned to Firebase Messaging (env=\(apnsEnv)).")
  }

  override func application(
    _ application: UIApplication,
    didFailToRegisterForRemoteNotificationsWithError error: Error
  ) {
    super.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
    pushDebugLog("[Push][iOS] Failed to register for remote notifications: \(error.localizedDescription)")
  }

  func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
    pushDebugLog("[Push][iOS] FCM registration token (native delegate): \(fcmToken ?? "null")")
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    let userInfo = notification.request.content.userInfo
    pushDebugLog("[Push][iOS] Foreground notification received: \(userInfo)")
    completionHandler([.banner, .list, .sound, .badge])
  }

  override func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    didReceive response: UNNotificationResponse,
    withCompletionHandler completionHandler: @escaping () -> Void
  ) {
    let userInfo = response.notification.request.content.userInfo
    pushDebugLog("[Push][iOS] Notification opened from background/terminated: \(userInfo)")
    completionHandler()
  }

  override func application(
    _ application: UIApplication,
    didReceiveRemoteNotification userInfo: [AnyHashable: Any],
    fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
  ) {
    pushDebugLog("[Push][iOS] didReceiveRemoteNotification(fetch): \(userInfo)")
    completionHandler(.newData)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
