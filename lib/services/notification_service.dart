import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // 1. Initialize function (App chalu thay tyare call karvu)
  static Future<void> initialize() async {
    // 💡 Jo platform WEB hoy, to plugin initialize na karo (Web support nathi)
    if (kIsWeb) return; 

    try {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
      );

      await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          // Jyare user notification par click kare tyare shu thavu joie e logic aya aave
          print("Notification Clicked: ${response.payload}");
        },
      );
      print("✅ Notification Service Initialized");
    } catch (e) {
      print("❌ Notification Init Error: $e");
    }
  }

  // 2. Recurring Auto-Payment Notification
  static Future<void> showRecurringNotification(String title, String amount) async {
    if (kIsWeb) return;
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'recurring_channel_id',
        'Recurring Payments',
        channelDescription: 'Auto-deduction notifications',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      await _notificationsPlugin.show(
        DateTime.now().millisecond + 1,
        '🔄 Auto Payment Done',
        '₹$amount auto-deducted for $title',
        const NotificationDetails(android: androidDetails),
        payload: 'recurring',
      );
    } catch (e) {
      print("❌ Recurring notification error: $e");
    }
  }

  // 3. Payment Notification dekhadva mate nu function
  static Future<void> showPaymentNotification(String amount, String receiver) async {
    // 💡 Web par notification skip karo, fakt mobile par dekhado
    if (kIsWeb) {
      print("🔔 Web (Console) Notification: ₹$amount sent to $receiver");
      return;
    }

    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'payment_channel_id', // Channel ID (Unique hovo joie)
        'Payment Notifications', // Channel Name
        channelDescription: 'Notifications for transaction updates',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
        playSound: true,
        enableVibration: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notificationsPlugin.show(
        DateTime.now().millisecond, // Unique ID darek notification mate
        'Payment Successful 🎉', 
        '₹$amount sent to $receiver successfully.', 
        notificationDetails,
        payload: 'payment_success', // Extra data jo joito hoy to
      );
    } catch (e) {
      print("❌ Error showing notification: $e");
    }
  }
}