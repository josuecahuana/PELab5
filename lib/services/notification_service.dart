import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../../models/medication_model.dart';

// RF-06, RF-12: Notificaciones de Medicación y Notificación Persistente
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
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
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Solicitar permisos
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final androidPlugin =
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    final iosPlugin = _notifications.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  void _onNotificationTapped(NotificationResponse response) {
    debugPrint('Notificación tocada: ${response.payload}');
    // Aquí se puede navegar a una pantalla específica
  }

  Future<void> scheduleMedicationNotification({
    required Medication medication,
    required int hour,
    required int minute,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // Si la hora ya pasó hoy, programar para mañana
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final notificationId = _generateNotificationId(medication.id, hour, minute);

      // RF-06: Notificación con sonido y vibración
      const androidDetails = AndroidNotificationDetails(
        'medication_reminders',
        'Recordatorios de Medicamentos',
        channelDescription: 'Notificaciones para tomar medicamentos',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        enableVibration: true,
        playSound: true,
        ongoing: true, // RF-12: Notificación persistente
        autoCancel: false,
        actions: [
          AndroidNotificationAction(
            'taken',
            'Ya lo tomé',
            showsUserInterface: true,
          ),
          AndroidNotificationAction(
            'skip',
            'Omitir',
            showsUserInterface: true,
          ),
        ],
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

      // Programar notificación recurrente diaria
      if (medication.frequency == 'daily') {
        await _notifications.zonedSchedule(
          notificationId,
          '💊 Hora de tomar ${medication.name}',
          'Dosis: ${medication.dose}\nRecuerda tomar tu medicamento',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: medication.id,
        );
      } else if (medication.frequency == 'weekly') {
        // Para semanal, programar para cada día específico
        for (final weekday in medication.weekDays ?? []) {
          var nextDate = _getNextWeekday(scheduledDate, weekday);
          await _notifications.zonedSchedule(
            (notificationId + weekday).toInt(),
            '💊 Hora de tomar ${medication.name}',
            'Dosis: ${medication.dose}\nRecuerda tomar tu medicamento',
            nextDate,
            details,
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
            payload: medication.id,
          );
        }
      }

      debugPrint('Notificación programada para ${medication.name} a las $hour:$minute');
    } catch (e) {
      debugPrint('Error programando notificación: $e');
    }
  }

  tz.TZDateTime _getNextWeekday(tz.TZDateTime date, int weekday) {
    var daysToAdd = weekday - date.weekday;
    if (daysToAdd <= 0) daysToAdd += 7;
    return date.add(Duration(days: daysToAdd));
  }

  int _generateNotificationId(String medicationId, int hour, int minute) {
    // Generar ID único combinando hash del medicationId con hora y minuto
    final hash = medicationId.hashCode;
    return (hash % 100000) * 10000 + hour * 100 + minute;
  }

  Future<void> cancelMedicationNotifications(String medicationId) async {
    // Cancelar todas las posibles notificaciones de este medicamento
    for (var hour = 0; hour < 24; hour++) {
      for (var minute = 0; minute < 60; minute += 15) {
        final id = _generateNotificationId(medicationId, hour, minute);
        await _notifications.cancel(id);
      }
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<void> showImmediateNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'immediate',
      'Notificaciones Inmediatas',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecond,
      title,
      body,
      details,
      payload: payload,
    );
  }
}