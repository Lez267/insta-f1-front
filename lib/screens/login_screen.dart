import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/f1_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Pre-fill with test credentials
    _usernameController.text = '';
    _passwordController.text = '';
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await _authService.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );

      if (mounted) {
        F1Theme.showSuccessSnackBar(context, '¡Bienvenido ${user.username}!');

        // Navigate to home screen
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: F1Colors.carbonBlack,
      body: F1TelemetryBackground(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                // 3. Apple Liquid Glassmorphic card
                child: F1GlassCard(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Dynamic Logo Box
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: F1Colors.red.withOpacity(0.12),
                            border: Border.all(color: F1Colors.red.withOpacity(0.3), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: F1Colors.red.withOpacity(0.2),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/f1logo.png',
                            width: 58,
                            height: 58,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.sports_motorsports,
                                size: 54,
                                color: F1Colors.highVisWhite,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Slanted sporty F1 title
                      Text(
                        'F1 INSTA',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: F1Colors.highVisWhite,
                              letterSpacing: 2.0,
                              fontStyle: FontStyle.italic,
                              shadows: [
                                Shadow(
                                  color: F1Colors.red.withOpacity(0.5),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Acceso al Paddock',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: F1Colors.telemetryGrey.withOpacity(0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 36),

                      // Username Field
                      TextField(
                        controller: _usernameController,
                        style: const TextStyle(color: F1Colors.highVisWhite),
                        decoration: InputDecoration(
                          hintText: 'Usuario',
                          hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                          prefixIcon: const Icon(Icons.person, color: F1Colors.telemetryGrey),
                          filled: true,
                          fillColor: Colors.black38,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.2)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: F1Colors.red, width: 1.5),
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 18),

                      // Password Field
                      TextField(
                        controller: _passwordController,
                        obscureText: true,
                        style: const TextStyle(color: F1Colors.highVisWhite),
                        decoration: InputDecoration(
                          hintText: 'Contraseña',
                          hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                          prefixIcon: const Icon(Icons.lock, color: F1Colors.telemetryGrey),
                          filled: true,
                          fillColor: Colors.black38,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.2)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(color: F1Colors.glassBorder.withOpacity(0.1)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: F1Colors.red, width: 1.5),
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 28),

                      // Error message
                      if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: F1Colors.red.withOpacity(0.15),
                            border: Border.all(color: F1Colors.red.withOpacity(0.5)),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: F1Colors.highVisWhite, fontWeight: FontWeight.bold),
                          ),
                        ),

                      // Login button with volume & reflection
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: const LinearGradient(
                            colors: [F1Colors.red, Color(0xFFC00500)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: F1Colors.red.withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: F1Colors.highVisWhite,
                                  ),
                                )
                              : const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: F1Colors.highVisWhite,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Link to Register
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '¿No tienes cuenta? ',
                            style: TextStyle(color: F1Colors.telemetryGrey),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (!_isLoading) {
                                Navigator.of(context).pushReplacementNamed('/register');
                              }
                            },
                            child: const Text(
                              'Regístrate aquí',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: F1Colors.red,
                                ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Test credentials board
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: F1Colors.glassBorder.withOpacity(0.08)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: F1Colors.kickSauber, // Neon Green indicator
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),

                                const Text(
                                  textAlign: TextAlign.center,
                                  'BIENVENIDO(A)',
                                  style: TextStyle(

                                    color: F1Colors.telemetryGrey,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 10,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        '© 2026 F1 INSTA. Todos los derechos reservados.\nDesarrollado por Alejandro Lez',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: F1Colors.telemetryGrey,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
