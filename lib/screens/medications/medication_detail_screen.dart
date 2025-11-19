import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/medication_model.dart';
import '../../providers/medication_provider.dart';
import 'add_medication_screen.dart';

// RF-08: Historial de Medicación
class MedicationDetailScreen extends StatelessWidget {
  final Medication medication;

  const MedicationDetailScreen({super.key, required this.medication});

  @override
  Widget build(BuildContext context) {
    final medicationProvider = Provider.of<MedicationProvider>(context);
    final stats = medicationProvider.getMedicationStats(medication.id);
    final history = medicationProvider.getMedicationHistory(medication.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(medication.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AddMedicationScreen(
                    medication: medication,
                  ),
                ),
              );
            },
            tooltip: 'Editar',
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _showDeleteDialog(context),
            tooltip: 'Eliminar',
          ),
        ],
      ),
      body: ListView(
        children: [
          // Información general
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.medication,
                          size: 32,
                          color:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              medication.name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Dosis: ${medication.dose}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildInfoRow(
                    context,
                    Icons.repeat,
                    'Frecuencia',
                    _getFrequencyText(medication.frequency),
                  ),
                  if (medication.frequency == 'weekly' &&
                      medication.weekDays != null) ...[
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      context,
                      Icons.calendar_today,
                      'Días',
                      _getWeekDaysText(medication.weekDays!),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _buildInfoRow(
                    context,
                    Icons.calendar_month,
                    'Inicio',
                    '${medication.startDate.day}/${medication.startDate.month}/${medication.startDate.year}',
                  ),
                  if (medication.endDate != null) ...[
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      context,
                      Icons.event_busy,
                      'Fin',
                      '${medication.endDate!.day}/${medication.endDate!.month}/${medication.endDate!.year}',
                    ),
                  ],
                  if (medication.notes != null) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    Text(
                      'Notas:',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      medication.notes!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Horarios
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Horarios de toma',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: medication.schedules.map((schedule) {
                      return Chip(
                        avatar: const Icon(Icons.access_time, size: 18),
                        label: Text(schedule),
                        labelStyle: const TextStyle(fontSize: 16),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),

          // Estadísticas
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estadísticas',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        context,
                        'Tomadas',
                        stats['taken'] ?? 0,
                        Colors.green,
                        Icons.check_circle,
                      ),
                      _buildStatItem(
                        context,
                        'Omitidas',
                        stats['missed'] ?? 0,
                        Colors.red,
                        Icons.cancel,
                      ),
                      _buildStatItem(
                        context,
                        'Retrasadas',
                        stats['delayed'] ?? 0,
                        Colors.orange,
                        Icons.access_time,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Historial
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Historial de medicación',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No hay registros aún',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...history.map((log) => _buildHistoryItem(context, log)),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
      BuildContext context,
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatItem(
      BuildContext context,
      String label,
      int value,
      Color color,
      IconData icon,
      ) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          value.toString(),
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildHistoryItem(BuildContext context, MedicationLog log) {
    final statusColor = log.status == 'taken'
        ? Colors.green
        : log.status == 'missed'
        ? Colors.red
        : Colors.orange;

    final statusText = log.status == 'taken'
        ? 'Tomada'
        : log.status == 'missed'
        ? 'Omitida'
        : 'Retrasada';

    final statusIcon = log.status == 'taken'
        ? Icons.check_circle
        : log.status == 'missed'
        ? Icons.cancel
        : Icons.access_time;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor),
        title: Text(
          '${log.scheduledTime.day}/${log.scheduledTime.month}/${log.scheduledTime.year} - ${log.scheduledTime.hour.toString().padLeft(2, '0')}:${log.scheduledTime.minute.toString().padLeft(2, '0')}',
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: log.takenTime != null
            ? Text(
          'Tomada a las ${log.takenTime!.hour.toString().padLeft(2, '0')}:${log.takenTime!.minute.toString().padLeft(2, '0')}',
        )
            : null,
        trailing: Chip(
          label: Text(statusText),
          backgroundColor: statusColor.withOpacity(0.2),
          labelStyle: TextStyle(
            color: statusColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getFrequencyText(String frequency) {
    switch (frequency) {
      case 'daily':
        return 'Diario';
      case 'weekly':
        return 'Semanal';
      default:
        return 'Personalizado';
    }
  }

  String _getWeekDaysText(List<int> weekDays) {
    final days = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];
    return weekDays.map((day) => days[day - 1]).join(', ');
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Medicamento'),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${medication.name}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final medicationProvider =
              Provider.of<MedicationProvider>(context, listen: false);
              await medicationProvider.deleteMedication(medication.id);
              if (context.mounted) {
                Navigator.pop(context); // Cerrar diálogo
                Navigator.pop(context); // Volver a lista
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Medicamento eliminado'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}