import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

/// NotificationService is a simple singleton wrapper around
/// `flutter_local_notifications` that handles initialization,
/// platform-specific permission requests, and showing local
/// notifications used by the app (for example: order placed).
///
/// Usage:
///   await NotificationService.instance.init();
///   NotificationService.instance.showOrderPlacedNotification(orderId, total);
class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  static NotificationService get instance => _instance;

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  /// Initialize the underlying plugin and request any platform
  /// permissions required (iOS alert/badge/sound, Android POST_NOTIFICATIONS).
  /// Also creates the Android notification channel used for orders.
  Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // No-op handler to ensure responses are registered; keep minimal to avoid side-effects
      },
    );

    // Android: create channel
    const androidChannel = AndroidNotificationChannel(
      'orders',
      'Orders',
      description: 'Order notifications',
      importance: Importance.max,
    );
    await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.createNotificationChannel(androidChannel);

  // iOS / macOS (Darwin): request permissions using the Darwin plugin implementation
  await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, badge: true, sound: true);

    // Android: request runtime POST_NOTIFICATIONS permission (Android 13+)
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }
  }

  /// Shows a simple local notification notifying the user that an order
  /// was placed. Includes the order id and formatted total.
  Future<void> showOrderPlacedNotification(int orderId, double total) async {
    const android = AndroidNotificationDetails(
      'orders',
      'Orders',
      channelDescription: 'Order notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const ios = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const detail = NotificationDetails(android: android, iOS: ios);
    await _plugin.show(orderId.hashCode, 'Order placed', 'Your order #$orderId was placed. Total: \$${total.toStringAsFixed(2)}', detail);
  }
}
