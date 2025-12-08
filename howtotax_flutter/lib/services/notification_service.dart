import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'database_helper.dart';

/// Notification service for tax deadline reminders
class NotificationService {
  static final NotificationService instance = NotificationService._init();
  static final FlutterLocalNotificationsPlugin _notifications = 
      FlutterLocalNotificationsPlugin();

  NotificationService._init();

  /// Initialize the notification service
  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Bangkok'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );
  }

  /// Request notification permissions
  Future<bool> requestPermission() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
    }

    final ios = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    return true;
  }

  /// Schedule tax deadline reminders for a given year
  Future<void> scheduleTaxDeadlineReminders(int taxYear) async {
    // Tax filing deadline: March 31st of the following year
    final deadlineYear = taxYear + 543 > 2567 ? taxYear + 1 : taxYear + 1;
    final deadline = DateTime(deadlineYear, 3, 31, 23, 59);

    // Cancel existing reminders
    await cancelAllReminders();

    // Schedule: 1 month before
    await _scheduleReminder(
      id: 1,
      title: '⏰ เตือนยื่นภาษี',
      body: 'เหลือเวลาอีก 1 เดือน! กำหนดยื่นภาษี 31 มี.ค. ปี $deadlineYear',
      scheduledDate: deadline.subtract(const Duration(days: 30)),
    );

    // Schedule: 1 week before
    await _scheduleReminder(
      id: 2,
      title: '⚠️ อย่าลืมยื่นภาษี!',
      body: 'เหลือเวลาอีก 7 วัน! กำหนดยื่นภาษี 31 มี.ค. ปี $deadlineYear',
      scheduledDate: deadline.subtract(const Duration(days: 7)),
    );

    // Schedule: 3 days before
    await _scheduleReminder(
      id: 3,
      title: '🚨 ใกล้หมดเขตยื่นภาษี!',
      body: 'เหลือเวลาอีก 3 วัน! กำหนดยื่น 31 มี.ค. ปี $deadlineYear',
      scheduledDate: deadline.subtract(const Duration(days: 3)),
    );

    // Schedule: 1 day before
    await _scheduleReminder(
      id: 4,
      title: '🔴 พรุ่งนี้หมดเขตยื่นภาษี!',
      body: 'กรุณายื่นภาษีภายในวันพรุ่งนี้ (31 มี.ค. ปี $deadlineYear)',
      scheduledDate: deadline.subtract(const Duration(days: 1)),
    );

    // Schedule: On the deadline day
    await _scheduleReminder(
      id: 5,
      title: '🚨 วันนี้หมดเขตยื่นภาษี!',
      body: 'วันสุดท้าย! กรุณายื่นภาษีภายในวันนี้',
      scheduledDate: deadline.subtract(const Duration(hours: 12)),
    );

    // Save reminder status
    await DatabaseHelper.instance.setSetting('reminders_enabled', 'true');
    await DatabaseHelper.instance.setSetting('reminder_year', taxYear.toString());
  }

  Future<void> _scheduleReminder({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // Don't schedule if date is in the past
    if (scheduledDate.isBefore(DateTime.now())) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'tax_reminders',
      'Tax Deadline Reminders',
      channelDescription: 'Notifications for tax filing deadlines',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all scheduled reminders
  Future<void> cancelAllReminders() async {
    await _notifications.cancelAll();
    await DatabaseHelper.instance.setSetting('reminders_enabled', 'false');
  }

  /// Check if reminders are enabled
  Future<bool> areRemindersEnabled() async {
    final enabled = await DatabaseHelper.instance.getSetting('reminders_enabled');
    return enabled == 'true';
  }

  /// Show immediate notification for testing
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'tax_reminders',
      'Tax Deadline Reminders',
      channelDescription: 'Notifications for tax filing deadlines',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      99,
      '✅ การแจ้งเตือนทำงานปกติ',
      'คุณจะได้รับการแจ้งเตือนก่อนกำหนดยื่นภาษี',
      details,
    );
  }

  void _onNotificationTap(NotificationResponse response) {
    // Handle notification tap - can navigate to specific screen
    // This would typically open the app's calculator or reminder screen
  }
}
