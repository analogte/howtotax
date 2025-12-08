import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/income_data.dart';

/// Service สำหรับจัดเก็บข้อมูลแบบ Local
class StorageService {
  static const String _boxName = 'income_records';
  static const String _settingsBoxName = 'settings';
  static late Box<IncomeData> _incomeBox;
  static late Box<dynamic> _settingsBox;

  /// Initialize Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IncomeDataAdapter());
    }

    // Open boxes
    _incomeBox = await Hive.openBox<IncomeData>(_boxName);
    _settingsBox = await Hive.openBox(_settingsBoxName);
  }

  // ============ Income Records ============

  /// บันทึกข้อมูลรายได้
  static Future<String> saveIncomeData(IncomeData data) async {
    final id = data.id.isEmpty ? const Uuid().v4() : data.id;
    final updatedData = data.copyWith(
      id: id,
      updatedAt: DateTime.now(),
    );
    await _incomeBox.put(id, updatedData);
    return id;
  }

  /// อ่านข้อมูลรายได้ทั้งหมด
  static List<IncomeData> getAllIncomeData() {
    return _incomeBox.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  /// อ่านข้อมูลรายได้ตาม ID
  static IncomeData? getIncomeData(String id) {
    return _incomeBox.get(id);
  }

  /// อ่านข้อมูลรายได้ล่าสุด
  static IncomeData? getLatestIncomeData() {
    final all = getAllIncomeData();
    return all.isNotEmpty ? all.first : null;
  }

  /// ลบข้อมูลรายได้
  static Future<void> deleteIncomeData(String id) async {
    await _incomeBox.delete(id);
  }

  /// ลบข้อมูลรายได้ทั้งหมด
  static Future<void> deleteAllIncomeData() async {
    await _incomeBox.clear();
  }

  /// อ่านข้อมูลรายได้ตามปีภาษี
  static List<IncomeData> getIncomeDataByYear(int year) {
    return _incomeBox.values.where((data) => data.taxYear == year).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // ============ Settings ============

  /// บันทึกการตั้งค่า
  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  /// อ่านการตั้งค่า
  static T? getSetting<T>(String key, {T? defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue) as T?;
  }

  /// บันทึกเวลาแจ้งเตือนภาษี
  static Future<void> setTaxReminderTime(DateTime time) async {
    await _settingsBox.put('taxReminderTime', time.toIso8601String());
  }

  /// อ่านเวลาแจ้งเตือนภาษี
  static DateTime? getTaxReminderTime() {
    final timeStr = _settingsBox.get('taxReminderTime') as String?;
    return timeStr != null ? DateTime.parse(timeStr) : null;
  }

  /// บันทึกสถานะเปิด/ปิดแจ้งเตือน
  static Future<void> setNotificationEnabled(bool enabled) async {
    await _settingsBox.put('notificationEnabled', enabled);
  }

  /// อ่านสถานะเปิด/ปิดแจ้งเตือน
  static bool isNotificationEnabled() {
    return _settingsBox.get('notificationEnabled', defaultValue: false) as bool;
  }

  /// บันทึกว่าเคยเปิดแอปครั้งแรกหรือยัง
  static Future<void> setFirstLaunchDone() async {
    await _settingsBox.put('isFirstLaunch', false);
  }

  /// ตรวจสอบว่าเป็นการเปิดแอปครั้งแรกหรือไม่
  static bool isFirstLaunch() {
    return _settingsBox.get('isFirstLaunch', defaultValue: true) as bool;
  }

  /// บันทึกธีม
  static Future<void> setDarkMode(bool isDark) async {
    await _settingsBox.put('isDarkMode', isDark);
  }

  /// อ่านธีม
  static bool isDarkMode() {
    return _settingsBox.get('isDarkMode', defaultValue: false) as bool;
  }

  /// ปิด Hive
  static Future<void> close() async {
    await Hive.close();
  }
}

/// Keys สำหรับ Settings
class SettingsKeys {
  static const String taxReminderTime = 'taxReminderTime';
  static const String notificationEnabled = 'notificationEnabled';
  static const String isFirstLaunch = 'isFirstLaunch';
  static const String isDarkMode = 'isDarkMode';
  static const String lastTaxYear = 'lastTaxYear';
  static const String userName = 'userName';
}
