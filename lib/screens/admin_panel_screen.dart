import 'dart:ui';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../models/user.dart';
import '../theme/f1_theme.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  final AuthService _authService = AuthService();
  late Future<List<User>> _usersFuture;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  void _loadUsers() {
    setState(() {
      _usersFuture = _authService.fetchAllUsers();
    });
  }

  Future<void> _handleDeleteUser(int id, String username) async {
    setState(() => _isLoading = true);
    try {
      await _authService.deleteUser(id);
      _loadUsers();
      if (mounted) {
        F1Theme.showSuccessSnackBar(context, 'Usuario $username eliminado correctamente.');
      }
    } catch (e) {
      _showErrorDialog('Error al eliminar usuario: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showDeleteConfirmation(int id, String username) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AlertDialog(
            backgroundColor: F1Colors.carbonGrey.withOpacity(0.9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: F1Colors.glassBorder.withOpacity(0.15)),
            ),
            title: const Text(
              '¿Eliminar usuario?',
              style: TextStyle(color: F1Colors.highVisWhite, fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Esta acción eliminará a "$username" de la base de datos permanentemente y lo expulsará del paddock.',
              style: const TextStyle(color: F1Colors.telemetryGrey),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar', style: TextStyle(color: F1Colors.telemetryGrey)),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _handleDeleteUser(id, username);
                },
                style: TextButton.styleFrom(foregroundColor: F1Colors.red),
                child: const Text('Eliminar', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: F1Colors.carbonGrey,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Error', style: TextStyle(color: F1Colors.red, fontWeight: FontWeight.bold)),
          content: Text(message, style: const TextStyle(color: F1Colors.highVisWhite)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK', style: TextStyle(color: F1Colors.highVisWhite)),
            ),
          ],
        );
      },
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'ROLE_ADMIN':
        return F1Colors.red;
      case 'ROLE_MODERATOR':
        return F1Colors.mclaren; // Papaya
      default:
        return F1Colors.racingBulls; // Electric Blue
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'ROLE_ADMIN':
        return 'ADMIN';
      case 'ROLE_MODERATOR':
        return 'MOD';
      default:
        return 'USER';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _authService.getUser();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: F1Colors.carbonBlack,
      appBar: AppBar(
        backgroundColor: F1Colors.carbonGrey.withOpacity(0.8),
        iconTheme: const IconThemeData(color: F1Colors.highVisWhite),
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings, color: F1Colors.red, size: 28),
            const SizedBox(width: 8),
            Text(
              'RACE CONTROL',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: F1Colors.highVisWhite,
                    letterSpacing: 1.5,
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ),
      ),
      body: F1TelemetryBackground(
        child: Stack(
          children: [
            FutureBuilder<List<User>>(
              future: _usersFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: F1Colors.red));
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: F1Colors.red, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: F1Colors.red, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _loadUsers,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: F1Colors.red,
                              foregroundColor: F1Colors.highVisWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final users = snapshot.data ?? [];
                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay usuarios registrados.',
                      style: TextStyle(color: F1Colors.telemetryGrey, fontStyle: FontStyle.italic),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final u = users[index];
                    final isMe = u.username == currentUser?.username;
                    
                    // Get the highest role color for left accent bar
                    final String highestRole = u.roles.contains('ROLE_ADMIN')
                        ? 'ROLE_ADMIN'
                        : (u.roles.contains('ROLE_MODERATOR') ? 'ROLE_MODERATOR' : 'ROLE_USER');
                    final accentColor = _getRoleColor(highestRole);

                    // 4. Fade & Slide Up entrance animation for list items
                    return TweenAnimationBuilder<double>(
                      duration: Duration(milliseconds: 300 + (index * 80)),
                      tween: Tween<double>(begin: 0.0, end: 1.0),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 30 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: F1GlassCard(
                          padding: EdgeInsets.zero, // Padding will be internal to listTile
                          child: IntrinsicHeight(
                            child: Row(
                              children: [
                                // Left racing stripe accent
                                Container(
                                  width: 5,
                                  decoration: BoxDecoration(
                                    color: accentColor,
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(24),
                                      bottomLeft: Radius.circular(24),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Row(
                                      children: [
                                        // Avatar Box
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: F1Colors.carbonDark,
                                          child: Text(
                                            u.username.substring(0, 1).toUpperCase(),
                                            style: const TextStyle(
                                              color: F1Colors.highVisWhite,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        // Details
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    u.username,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      color: F1Colors.highVisWhite,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                  if (isMe)
                                                    Container(
                                                      margin: const EdgeInsets.only(left: 8),
                                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: F1Colors.glassBorder.withOpacity(0.1),
                                                        border: Border.all(color: F1Colors.glassBorder, width: 0.8),
                                                        borderRadius: BorderRadius.circular(6),
                                                      ),
                                                      child: const Text(
                                                        'TÚ',
                                                        style: TextStyle(
                                                          fontSize: 9,
                                                          fontWeight: FontWeight.w900,
                                                          color: F1Colors.highVisWhite,
                                                          letterSpacing: 0.5,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                u.email ?? 'Sin correo registrado',
                                                style: const TextStyle(color: F1Colors.telemetryGrey, fontSize: 13),
                                              ),
                                              const SizedBox(height: 8),
                                              // Badges
                                              Wrap(
                                                spacing: 6,
                                                children: u.roles.map((role) {
                                                  final roleColor = _getRoleColor(role);
                                                  return Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: roleColor.withOpacity(0.12),
                                                      border: Border.all(color: roleColor.withOpacity(0.4), width: 1.0),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Text(
                                                      _getRoleLabel(role),
                                                      style: TextStyle(
                                                        color: roleColor,
                                                        fontSize: 9,
                                                        fontWeight: FontWeight.w900,
                                                        letterSpacing: 0.5,
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Remove/Ban button
                                        if (!isMe)
                                          IconButton(
                                            icon: const Icon(Icons.person_remove_outlined, color: F1Colors.red),
                                            onPressed: () => _showDeleteConfirmation(u.id ?? 0, u.username),
                                            tooltip: 'Eliminar usuario de la pista',
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            if (_isLoading)
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  color: Colors.black38,
                  child: const Center(
                    child: CircularProgressIndicator(color: F1Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
