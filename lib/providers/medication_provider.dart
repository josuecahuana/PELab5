import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import '../models/medication_model.dart';
import '../services/notification_service.dart';

class MedicationProvider extends ChangeNotifier {
  final Box<Medication> _medBox = Hive.box<Medication>('medications');
  final NotificationService _notif = NotificationService();

  MedicationProvider() {
    _notif.initialize();
  }

  /// Obtener medicamentos por usuario
  List<Medication> getMedicationsForUser(String userId) {
    return _medBox.values
        .where((med) => med.userId == userId)
        .toList();
  }

  /// Agregar medicamento
  Future<bool> addMedication(Medication medication) async {
    try {
      await _medBox.put(medication.id, medication);

      // Programar notificaciones por cada horario
      for (final schedule in medication.schedules) {
        final parts = schedule.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        await _notif.scheduleMedicationNotification(
          medication: medication,
          hour: hour,
          minute: minute,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error agregando medicamento: $e');
      return false;
    }
  }

  /// Actualizar medicamento
  Future<bool> updateMedication(Medication medication) async {
    try {
      // Cancelar notificaciones anteriores
      await _notif.cancelMedicationNotifications(medication.id);

      await medication.save();

      // Re-programar notificaciones con los nuevos datos
      for (final schedule in medication.schedules) {
        final parts = schedule.split(':');
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        await _notif.scheduleMedicationNotification(
          medication: medication,
          hour: hour,
          minute: minute,
        );
      }

      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error actualizando medicamento: $e');
      return false;
    }
  }

  /// Eliminar medicamento
  Future<void> deleteMedication(String medicationId) async {
    try {
      await _notif.cancelMedicationNotifications(medicationId);
      await _medBox.delete(medicationId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error eliminando medicamento: $e');
    }
  }

  /// Registrar una toma
  /// status = taken | missed | delayed
  Future<void> registerLog(String medId, MedicationLog log) async {
    final medication = _medBox.get(medId);
    if (medication == null) return;

    medication.logs.add(log);
    await medication.save();
    notifyListeners();
  }

  /// Lista de logs
  List<MedicationLog> getMedicationHistory(String medId) {
    final med = _medBox.get(medId);
    return med?.logs ?? [];
  }

  /// Estadísticas de: tomadas / omitidas / retrasadas
  Map<String, int> getMedicationStats(String medId) {
    final med = _medBox.get(medId);
    if (med == null) return {'taken': 0, 'missed': 0, 'delayed': 0};

    int taken = 0;
    int missed = 0;
    int delayed = 0;

    for (final log in med.logs) {
      switch (log.status) {
        case 'taken':
          taken++;
          break;
        case 'missed':
          missed++;
          break;
        case 'delayed':
          delayed++;
          break;
      }
    }

    return {
      'taken': taken,
      'missed': missed,
      'delayed': delayed,
    };
  }

  /// Obtener medicamentos agrupados por fecha dentro de un rango
  Map<DateTime, List<Medication>> getMedicationsByDate(
      String userId,
      DateTime start,
      DateTime end,
      ) {
    final meds = getMedicationsForUser(userId);
    final Map<DateTime, List<Medication>> result = {};

    for (final med in meds) {
      // Si está fuera del rango total, ignorar
      if (med.endDate != null && med.endDate!.isBefore(start)) continue;
      if (med.startDate.isAfter(end)) continue;

      // Determinar rango real de seguimiento
      final actualStart = med.startDate.isAfter(start) ? med.startDate : start;
      final actualEnd = med.endDate != null && med.endDate!.isBefore(end)
          ? med.endDate!
          : end;

      // Generar fechas entre actualStart y actualEnd
      for (DateTime date = actualStart;
      date.isBefore(actualEnd.add(const Duration(days: 1)));
      date = date.add(const Duration(days: 1))) {

        bool shouldAdd = false;

        if (med.frequency == "daily") {
          shouldAdd = true;
        } else if (med.frequency == "weekly" && med.weekDays != null) {
          if (med.weekDays!.contains(date.weekday)) {
            shouldAdd = true;
          }
        }

        if (shouldAdd) {
          final key = DateTime(date.year, date.month, date.day);

          if (!result.containsKey(key)) {
            result[key] = [];
          }
          result[key]!.add(med);
        }
      }
    }

    return result;
  }
}
