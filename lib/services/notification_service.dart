import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/student.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(initSettings);
    
    // Only request iOS permissions here, Android is handled separately
    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> scheduleFeeReminder(Student student, String batchName) async {
    final dueDate = student.getNextDueDate();
    final reminderDate = dueDate.subtract(const Duration(days: 2));
    
    // Only schedule if reminder date is in the future
    if (reminderDate.isAfter(DateTime.now())) {
      final scheduledDate = tz.TZDateTime.from(reminderDate, tz.local);

      // Classic notification style with rich content
      final androidDetails = AndroidNotificationDetails(
        'fee_reminders',
        'Fee Reminders',
        channelDescription: 'Reminders for upcoming fee payments',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(
          '${student.name} has a fee payment of ₹${student.monthlyFee.toStringAsFixed(0)} due on ${_formatDate(dueDate)}.\n\nBatch: $batchName\nParent: ${student.parentPhone}',
          htmlFormatBigText: true,
          contentTitle: '📚 Fee Payment Reminder',
          htmlFormatContentTitle: true,
          summaryText: 'Tuition Manager',
          htmlFormatSummaryText: true,
        ),
        ticker: 'Fee payment reminder',
        sound: const RawResourceAndroidNotificationSound('notification'),
        enableVibration: true,
        enableLights: true,
        color: const Color(0xFF8c52ff),
        ledColor: const Color(0xFF8c52ff),
        ledOnMs: 1000,
        ledOffMs: 500,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        subtitle: 'Fee Payment Due Soon',
        threadIdentifier: 'fee_reminders',
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.zonedSchedule(
        student.id.hashCode,
        '📚 Fee Payment Reminder',
        '${student.name} - ₹${student.monthlyFee.toStringAsFixed(0)} due on ${_formatDate(dueDate)}',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> showImmediateFeeReminder(
      Student student, String batchName) async {
    final dueDate = student.getNextDueDate();

    final androidDetails = AndroidNotificationDetails(
      'fee_reminders',
      'Fee Reminders',
      channelDescription: 'Reminders for upcoming fee payments',
      importance: Importance.max,
      priority: Priority.max,
      styleInformation: BigTextStyleInformation(
        '${student.name} has a fee payment of ₹${student.monthlyFee.toStringAsFixed(0)} due on ${_formatDate(dueDate)}.\n\nBatch: $batchName\nParent: ${student.parentPhone}\n\nPlease ensure timely payment.',
        htmlFormatBigText: true,
        contentTitle: '📚 Fee Payment Reminder',
        htmlFormatContentTitle: true,
        summaryText: 'Tuition Manager',
        htmlFormatSummaryText: true,
      ),
      ticker: 'Fee payment reminder',
      enableVibration: true,
      enableLights: true,
      color: const Color(0xFF8c52ff),
      ledColor: const Color(0xFF8c52ff),
      ledOnMs: 1000,
      ledOffMs: 500,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      subtitle: 'Fee Payment Due Soon',
      threadIdentifier: 'fee_reminders',
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      student.id.hashCode,
      '📚 Fee Payment Reminder',
      '${student.name} - ₹${student.monthlyFee.toStringAsFixed(0)} due on ${_formatDate(dueDate)}',
      notificationDetails,
    );
  }

  Future<void> cancelNotification(String studentId) async {
    await _notifications.cancel(studentId.hashCode);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
