import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'storage_service.dart';

/// Service สำหรับจัดการการแจ้งเตือน
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  /// Initialize notifications
  static Future<void> init() async {
    if (_isInitialized) return;

    // Initialize timezone
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Bangkok'));

    // Android settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _isInitialized = true;
  }

  /// Handle notification tap
  static void _onNotificationTap(NotificationResponse response) {
    // Handle when user taps notification
    // Can navigate to specific screen based on payload
  }

  /// Request notification permission
  static Future<bool> requestPermission() async {
    final android = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    // iOS automatically asks for permission on first notification
    return true;
  }

  /// Schedule tax filing reminder
  /// ยื่นภาษี: 1 มกราคม - 31 มีนาคม ของทุกปี
  static Future<void> scheduleTaxReminder({
    required int year,
    DateTime? customDate,
  }) async {
    await init();

    // ยกเลิก reminder เก่า
    await cancelTaxReminder();

    // กำหนดวันแจ้งเตือน (ค่าเริ่มต้น: 1 มกราคม)
    final reminderDate = customDate ??
        DateTime(year, 1, 1, 9, 0); // 9 โมงเช้าวันที่ 1 มกราคม

    final scheduledDate = tz.TZDateTime.from(reminderDate, tz.local);

    // ถ้าวันแจ้งเตือนผ่านไปแล้ว ให้ตั้งปีถัดไป
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return scheduleTaxReminder(year: year + 1, customDate: customDate);
    }

    await _notifications.zonedSchedule(
      _NotificationIds.taxReminder,
      '📋 ถึงเวลายื่นภาษีแล้ว!',
      'ระยะเวลายื่นภาษี: 1 ม.ค. - 31 มี.ค. ${year} กดเพื่อคำนวณภาษีของคุณ',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tax_reminder',
          'การแจ้งเตือนภาษี',
          channelDescription: 'แจ้งเตือนช่วงเวลายื่นภาษี',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
          styleInformation: BigTextStyleInformation(
            'ระยะเวลายื่นภาษีเงินได้บุคคลธรรมดา: 1 มกราคม - 31 มีนาคม\n\nกดเพื่อเปิดแอป HowToTax และคำนวณภาษีของคุณ',
          ),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'tax_reminder_${year}',
    );

    // บันทึกเวลาแจ้งเตือน
    await StorageService.setTaxReminderTime(reminderDate);
    await StorageService.setNotificationEnabled(true);
  }

  /// Schedule multiple reminders for tax season
  static Future<void> scheduleTaxSeasonReminders(int year) async {
    await init();

    // แจ้งเตือนหลายครั้งในช่วงยื่นภาษี
    final reminders = [
      _ReminderData(
        id: _NotificationIds.taxReminderStart,
        date: DateTime(year, 1, 1, 9, 0),
        title: '📋 เริ่มช่วงยื่นภาษีแล้ว!',
        body: 'ระยะเวลายื่นภาษี: 1 ม.ค. - 31 มี.ค. ${year}',
      ),
      _ReminderData(
        id: _NotificationIds.taxReminderMid,
        date: DateTime(year, 2, 15, 9, 0),
        title: '⏰ อย่าลืมยื่นภาษี!',
        body: 'เหลือเวลาอีก 1.5 เดือน ก่อนหมดเขตยื่นภาษี',
      ),
      _ReminderData(
        id: _NotificationIds.taxReminderEnd,
        date: DateTime(year, 3, 15, 9, 0),
        title: '🚨 ใกล้หมดเขตยื่นภาษีแล้ว!',
        body: 'เหลือเวลาอีก 2 สัปดาห์! อย่าลืมยื่นภาษีก่อน 31 มี.ค.',
      ),
    ];

    for (final reminder in reminders) {
      final scheduledDate = tz.TZDateTime.from(reminder.date, tz.local);

      if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
        await _notifications.zonedSchedule(
          reminder.id,
          reminder.title,
          reminder.body,
          scheduledDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'tax_reminder',
              'การแจ้งเตือนภาษี',
              channelDescription: 'แจ้งเตือนช่วงเวลายื่นภาษี',
              importance: Importance.high,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  /// Cancel tax reminder
  static Future<void> cancelTaxReminder() async {
    await _notifications.cancel(_NotificationIds.taxReminder);
    await _notifications.cancel(_NotificationIds.taxReminderStart);
    await _notifications.cancel(_NotificationIds.taxReminderMid);
    await _notifications.cancel(_NotificationIds.taxReminderEnd);
    await StorageService.setNotificationEnabled(false);
  }

  /// Cancel all notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
    await StorageService.setNotificationEnabled(false);
  }

  /// Show immediate notification (for testing)
  static Future<void> showTestNotification() async {
    await init();

    await _notifications.show(
      _NotificationIds.test,
      '🧪 ทดสอบการแจ้งเตือน',
      'การแจ้งเตือนทำงานปกติ!',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test',
          'ทดสอบ',
          channelDescription: 'ช่องทดสอบการแจ้งเตือน',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// Get pending notifications
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  /// Check if notification is scheduled
  static Future<bool> isNotificationScheduled(int id) async {
    final pending = await getPendingNotifications();
    return pending.any((n) => n.id == id);
  }
}

/// Notification IDs
class _NotificationIds {
  static const int taxReminder = 1;
  static const int taxReminderStart = 2;
  static const int taxReminderMid = 3;
  static const int taxReminderEnd = 4;
  static const int test = 99;
}

/// Helper class for reminder data
class _ReminderData {
  final int id;
  final DateTime date;
  final String title;
  final String body;

  _ReminderData({
    required this.id,
    required this.date,
    required this.title,
    required this.body,
  });
}
