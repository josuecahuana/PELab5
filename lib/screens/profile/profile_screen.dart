import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/theme_provider.dart';
import 'edit_profile_screen.dart';

// RF-14: Gestión de Perfil, RF-15: Cerrar Sesión
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final user = userProvider.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('No hay usuario autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const EditProfileScreen(),
                ),
              );
            },
            tooltip: 'Editar perfil',
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer,
                  Theme.of(context).colorScheme.surface,
                ],
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: user.photoUrl != null
                      ? ClipOval(
                    child: Image.network(
                      user.photoUrl!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildDefaultAvatar(user.name),
                    ),
                  )
                      : _buildDefaultAvatar(user.name),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Miembro desde ${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // RF-10: Modo Accesible
          Card(
            margin: const EdgeInsets.all(8),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Configuración'),
                  leading: const Icon(Icons.settings),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  dense: true,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Modo Accesible'),
                  subtitle: const Text('Textos grandes y botones amplios'),
                  secondary: const Icon(Icons.accessibility),
                  value: themeProvider.isAccessibleMode,
                  onChanged: (_) => themeProvider.toggleAccessibleMode(),
                ),
                SwitchListTile(
                  title: const Text('Modo Oscuro'),
                  subtitle: const Text('Reducir el brillo de la pantalla'),
                  secondary: const Icon(Icons.dark_mode),
                  value: themeProvider.isDarkMode,
                  onChanged: (_) => themeProvider.toggleDarkMode(),
                ),
              ],
            ),
          ),

          Card(
            margin: const EdgeInsets.all(8),
            child: Column(
              children: [
                ListTile(
                  title: const Text('Información'),
                  leading: const Icon(Icons.info),
                  trailing: const Icon(Icons.keyboard_arrow_down),
                  dense: true,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.policy),
                  title: const Text('Política de Privacidad'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showDialog(
                      context,
                      'Política de Privacidad',
                      'Esta aplicación almacena todos los datos localmente en tu dispositivo. No compartimos información con terceros.',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: const Text('Términos y Condiciones'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showDialog(
                      context,
                      'Términos y Condiciones',
                      'Al usar esta aplicación, aceptas usarla bajo tu propia responsabilidad. Consulta a tu médico para instrucciones médicas.',
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Acerca de'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showDialog(
                      context,
                      'Acerca de',
                      'Recordatorio de Medicamentos v1.0.0\n\nDesarrollado para ayudar a las personas a llevar un mejor control de sus medicamentos.',
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // RF-15: Cerrar Sesión
          Padding(
            padding: const EdgeInsets.all(16),
            child: OutlinedButton.icon(
              onPressed: () => _showLogoutDialog(context),
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDefaultAvatar(String name) {
    return Text(
      name.isNotEmpty ? name[0].toUpperCase() : '?',
      style: const TextStyle(
        fontSize: 48,
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              final userProvider =
              Provider.of<UserProvider>(context, listen: false);
              await userProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                      (route) => false,
                );
              }
            },
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}