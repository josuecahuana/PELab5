import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/medication_provider.dart';
import '../../models/medication_model.dart';

class AddMedicationScreen extends StatefulWidget {
  final Medication? medication; // Para editar

  const AddMedicationScreen({super.key, this.medication});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _doseController = TextEditingController();
  final _notesController = TextEditingController();

  String _frequency = 'daily';
  List<TimeOfDay> _schedules = [const TimeOfDay(hour: 8, minute: 0)];
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  List<int> _selectedWeekDays = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.medication != null) {
      _loadMedication();
    }
  }

  void _loadMedication() {
    final med = widget.medication!;
    _nameController.text = med.name;
    _doseController.text = med.dose;
    _notesController.text = med.notes ?? '';
    _frequency = med.frequency;
    _startDate = med.startDate;
    _endDate = med.endDate;
    _selectedWeekDays = med.weekDays ?? [];

    _schedules = med.schedules.map((schedule) {
      final parts = schedule.split(':');
      return TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
    }).toList();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _doseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveMedication() async {
    if (!_formKey.currentState!.validate()) return;

    if (_schedules.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrega al menos un horario'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final medicationProvider =
    Provider.of<MedicationProvider>(context, listen: false);

    final medication = Medication(
      id: widget.medication?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userProvider.currentUser!.id,
      name: _nameController.text.trim(),
      dose: _doseController.text.trim(),
      frequency: _frequency,
      schedules: _schedules.map((time) {
        return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      }).toList(),
      startDate: _startDate,
      endDate: _endDate,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      weekDays: _frequency == 'weekly' ? _selectedWeekDays : null,
      logs: widget.medication?.logs ?? [],
    );

    bool success;
    if (widget.medication != null) {
      success = await medicationProvider.updateMedication(medication);
    } else {
      success = await medicationProvider.addMedication(medication);
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.medication != null
              ? 'Medicamento actualizado'
              : 'Medicamento agregado'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar el medicamento'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.medication != null
            ? 'Editar Medicamento'
            : 'Agregar Medicamento'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nombre del medicamento *',
                prefixIcon: Icon(Icons.medication),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa el nombre';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _doseController,
              decoration: const InputDecoration(
                labelText: 'Dosis *',
                prefixIcon: Icon(Icons.science),
                border: OutlineInputBorder(),
                hintText: 'Ej: 500mg, 1 tableta',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Ingresa la dosis';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Frecuencia',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'daily', label: Text('Diario'), icon: Icon(Icons.today)),
                ButtonSegment(value: 'weekly', label: Text('Semanal'), icon: Icon(Icons.date_range)),
              ],
              selected: {_frequency},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() => _frequency = newSelection.first);
              },
            ),
            if (_frequency == 'weekly') ...[
              const SizedBox(height: 16),
              Text(
                'Días de la semana',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildWeekDayChip('L', 1),
                  _buildWeekDayChip('M', 2),
                  _buildWeekDayChip('X', 3),
                  _buildWeekDayChip('J', 4),
                  _buildWeekDayChip('V', 5),
                  _buildWeekDayChip('S', 6),
                  _buildWeekDayChip('D', 7),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Horarios de toma',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: _addSchedule,
                  tooltip: 'Agregar horario',
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._schedules.asMap().entries.map((entry) {
              final index = entry.key;
              final time = entry.value;
              return _buildScheduleItem(index, time);
            }),
            const SizedBox(height: 24),
            ListTile(
              title: const Text('Fecha de inicio'),
              subtitle: Text(
                '${_startDate.day}/${_startDate.month}/${_startDate.year}',
              ),
              leading: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _startDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => _startDate = date);
                }
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Fecha de finalización'),
              subtitle: _endDate != null
                  ? Text('${_endDate!.day}/${_endDate!.month}/${_endDate!.year}')
                  : const Text('Sin fecha de fin'),
              value: _endDate != null,
              onChanged: (value) async {
                if (value) {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _startDate.add(const Duration(days: 7)),
                    firstDate: _startDate,
                    lastDate: DateTime.now().add(const Duration(days: 730)),
                  );
                  if (date != null) {
                    setState(() => _endDate = date);
                  }
                } else {
                  setState(() => _endDate = null);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notas (opcional)',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
                hintText: 'Instrucciones adicionales',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveMedication,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : Text(widget.medication != null ? 'Actualizar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDayChip(String label, int day) {
    final isSelected = _selectedWeekDays.contains(day);
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          if (selected) {
            _selectedWeekDays.add(day);
          } else {
            _selectedWeekDays.remove(day);
          }
          _selectedWeekDays.sort();
        });
      },
    );
  }

  Widget _buildScheduleItem(int index, TimeOfDay time) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.access_time),
        title: Text(time.format(context)),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            if (_schedules.length > 1) {
              setState(() => _schedules.removeAt(index));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Debe haber al menos un horario'),
                ),
              );
            }
          },
        ),
        onTap: () async {
          final newTime = await showTimePicker(
            context: context,
            initialTime: time,
          );
          if (newTime != null) {
            setState(() => _schedules[index] = newTime);
          }
        },
      ),
    );
  }

  void _addSchedule() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _schedules.add(time));
    }
  }
}