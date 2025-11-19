import 'package:flutter/material.dart';

// RF-13: Sección de Instrucciones
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayuda e Instrucciones'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildWelcomeCard(context),
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            icon: Icons.add_circle,
            title: 'Agregar un Medicamento',
            steps: [
              'Ve a la pantalla de "Medicamentos"',
              'Presiona el botón "Agregar" en la parte inferior',
              'Completa el formulario con el nombre y dosis',
              'Selecciona la frecuencia (diaria o semanal)',
              'Agrega los horarios en que debes tomarlo',
              'Opcionalmente, establece una fecha de fin',
              'Presiona "Guardar"',
            ],
          ),
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            icon: Icons.edit,
            title: 'Editar o Eliminar un Medicamento',
            steps: [
              'Toca el medicamento que deseas modificar',
              'En la pantalla de detalle verás un botón de editar',
              'Realiza los cambios necesarios',
              'Para eliminar, usa el botón "Eliminar" en la misma pantalla',
            ],
          ),
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            icon: Icons.notifications,
            title: 'Cómo Funcionan las Notificaciones',
            steps: [
              'Recibirás una alerta cuando sea hora de tomar tu medicamento',
              'La notificación incluirá el nombre y la dosis',
              'Puedes marcarla como "Tomada" o "Omitida"',
              'Las notificaciones permanecen hasta que respondas',
              'Asegúrate de dar permisos de notificación a la app',
            ],
          ),
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            icon: Icons.calendar_today,
            title: 'Usar el Calendario',
            steps: [
              'Ve a la pestaña "Calendario"',
              'Verás todos tus medicamentos programados',
              'Los días con medicamentos se marcan en el calendario',
              'Toca un día para ver los detalles',
              'Puedes revisar tu historial completo',
            ],
          ),
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            icon: Icons.accessibility,
            title: 'Modo Accesible',
            steps: [
              'Ve a tu "Perfil"',
              'Activa el "Modo Accesible"',
              'Los textos y botones serán más grandes',
              'La app será más fácil de usar',
              'También puedes activar el modo oscuro',
            ],
          ),
          const SizedBox(height: 16),
          _buildTipsCard(context),
          const SizedBox(height: 16),
          _buildContactCard(context),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.support_agent,
              size: 64,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: 16),
            Text(
              '¡Bienvenido a la Ayuda!',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aquí encontrarás instrucciones sencillas para usar cada función de la aplicación',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpSection(
      BuildContext context, {
        required IconData icon,
        required String title,
        required List<String> steps,
      }) {
    return Card(
      child: ExpansionTile(
        leading: Icon(icon, size: 32),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: steps.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor:
                        Theme.of(context).colorScheme.primary,
                        child: Text(
                          '${entry.key + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsCard(BuildContext context) {
    return Card(
      color: Colors.amber[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber[700]),
                const SizedBox(width: 8),
                Text(
                  'Consejos Útiles',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTipItem('Configura alarmas con suficiente antelación'),
            _buildTipItem('Revisa tu historial regularmente'),
            _buildTipItem('No olvides actualizar las fechas de finalización'),
            _buildTipItem('Usa notas para instrucciones especiales'),
            _buildTipItem('Mantén la app actualizada para mejor rendimiento'),
          ],
        ),
      ),
    );
  }

  Widget _buildTipItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, size: 20, color: Colors.green),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.contact_support),
                const SizedBox(width: 8),
                Text(
                  '¿Necesitas más ayuda?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Si tienes problemas o sugerencias, puedes contactarnos:',
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('soporte@medicamentos.app'),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('+51 999 888 777'),
              dense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }
}