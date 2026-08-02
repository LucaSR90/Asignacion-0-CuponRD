import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/app_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) context.go('/login');
  }

  void _showSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final isDarkMode = ref.watch(themeProvider);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Ajustes',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Modo Oscuro'),
                    subtitle: const Text('Cambiar el tema de la aplicación'),
                    value: isDarkMode,
                    activeColor: Colors.orange,
                    onChanged: (value) {
                      ref.read(themeProvider.notifier).state = value;
                    },
                    secondary: Icon(
                      isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      color: isDarkMode ? Colors.orange : Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ayuda y Soporte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('¿Tienes alguna duda o problema?'),
            const SizedBox(height: 16),
            const Text('FAQ:', style: TextStyle(fontWeight: FontWeight.bold)),
            const Text('• ¿Cómo redimir un cupón?'),
            const Text('• Problemas con el escáner OCR.'),
            const Text('• Gestión de mi cuenta.'),
            const SizedBox(height: 16),
            const Text('Contacto directo:'),
            Text('soporte@cuponrd.com', style: TextStyle(color: Colors.blue[700])),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              // Simulación de envío de correo
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Abriendo cliente de correo...')),
              );
            },
            child: const Text('Contactar'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CuponRD',
      applicationVersion: 'v1.0.0',
      applicationIcon: const Icon(Icons.card_giftcard, size: 50, color: Colors.orange),
      children: [
        const SizedBox(height: 16),
        const Text(
          'CuponRD es tu plataforma líder de descuentos en República Dominicana. '
          'Ahorra en tus tiendas favoritas con nuestra tecnología de escaneo e IA.',
        ),
        const SizedBox(height: 16),
        const Text('Proyecto final de Aplicaciones Móviles.', style: TextStyle(fontStyle: FontStyle.italic)),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;
    final isGuest = user == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (!isGuest)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => _signOut(context),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // User Avatar & Name
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.orange[100],
                    child: Text(
                      isGuest ? '?' : (user.displayName?.substring(0, 1).toUpperCase() ?? user.email?.substring(0, 1).toUpperCase() ?? 'U'),
                      style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.orange[800]),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isGuest ? 'Invitado' : (user.displayName ?? 'Usuario de CuponRD'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    isGuest ? 'Inicia sesión para más beneficios' : (user.email ?? ''),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),

            // Membership Info
            if (!isGuest) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50]?.withOpacity(ref.watch(themeProvider) ? 0.1 : 1.0),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_user, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Estado de Cuenta', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          'Miembro desde ${user.metadata.creationTime != null ? DateFormat('MMMM yyyy').format(user.metadata.creationTime!) : '2026'}',
                          style: TextStyle(color: Colors.blue[800], fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Menu Items
            _buildMenuItem(context, Icons.settings_outlined, 'Ajustes', () => _showSettings(context, ref)),
            _buildMenuItem(context, Icons.help_outline, 'Ayuda y Soporte', () => _showHelpSupport(context)),
            _buildMenuItem(context, Icons.info_outline, 'Acerca de CuponRD', () => _showAbout(context)),

            const SizedBox(height: 40),

            if (isGuest)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Iniciar Sesión'),
                ),
              )
            else
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => _signOut(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                  ),
                  child: const Text('Cerrar Sesión'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[700]),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
