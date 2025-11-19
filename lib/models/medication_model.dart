import 'package:hive/hive.dart';

part 'medication_model.g.dart';

/// -----------------------------
///   Medication Log (Historial)
/// -----------------------------
@HiveType(typeId: 2)
class MedicationLog extends HiveObject {
  @HiveField(0)
  DateTime scheduledTime;

  @HiveField(1)
  DateTime? takenTime;

  /// taken | missed | delayed
  @HiveField(2)
  String status;

  MedicationLog({
    required this.scheduledTime,
    required this.status,
    this.takenTime,
  });

  Map<String, dynamic> toMap() {
    return {
      'scheduledTime': scheduledTime.toIso8601String(),
      'takenTime': takenTime?.toIso8601String(),
      'status': status,
    };
  }

  factory MedicationLog.fromMap(Map<String, dynamic> map) {
    return MedicationLog(
      scheduledTime: DateTime.parse(map['scheduledTime']),
      takenTime:
      map['takenTime'] != null ? DateTime.parse(map['takenTime']) : null,
      status: map['status'],
    );
  }
}

/// -----------------------------
///       Medication Model
/// -----------------------------
@HiveType(typeId: 1)
class Medication extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String dose;

  /// daily | weekly
  @HiveField(4)
  String frequency;

  /// ["08:00", "14:00"]
  @HiveField(5)
  List<String> schedules;

  @HiveField(6)
  DateTime startDate;

  @HiveField(7)
  DateTime? endDate;

  @HiveField(8)
  String? notes;

  /// [1, 3, 5] = lunes, miércoles, viernes
  @HiveField(9)
  List<int>? weekDays;

  /// historial de tomas +
  @HiveField(10)
  List<MedicationLog> logs;

  Medication({
    required this.id,
    required this.userId,
    required this.name,
    required this.dose,
    required this.frequency,
    required this.schedules,
    required this.startDate,
    required this.endDate,
    required this.logs,
    this.notes,
    this.weekDays,
  });

  /// Medicamento activo según fechas
  bool get isActive {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final start = DateTime(startDate.year, startDate.month, startDate.day);

    // Si aún no ha empezado
    if (start.isAfter(today)) return false;

    // Si tiene fecha de fin y ya pasó
    if (endDate != null) {
      final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (end.isBefore(today)) return false;
    }

    // Caso general: está vigente
    return true;
  }


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'dose': dose,
      'frequency': frequency,
      'schedules': schedules,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'notes': notes,
      'weekDays': weekDays,
      'logs': logs.map((e) => e.toMap()).toList(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'],
      userId: map['userId'],
      name: map['name'],
      dose: map['dose'],
      frequency: map['frequency'],
      schedules: List<String>.from(map['schedules']),
      startDate: DateTime.parse(map['startDate']),
      endDate:
      map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      notes: map['notes'],
      weekDays:
      map['weekDays'] != null ? List<int>.from(map['weekDays']) : null,
      logs: map['logs'] != null
          ? (map['logs'] as List)
          .map((log) => MedicationLog.fromMap(log))
          .toList()
          : [],
    );
  }
}
