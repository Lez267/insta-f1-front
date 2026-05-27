import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/f1_theme.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  final String _selectedRole = 'user'; // Default standard user
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignup() async {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (username.isEmpty || email.isEmpty || password.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor, llena todos los campos.';
      });
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _errorMessage = 'Por favor, ingresa un correo electrónico válido.';
      });
      return;
    }

    if (password.length < 6) {
      setState(() {
        _errorMessage = 'La contraseña debe tener al menos 6 caracteres.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.register(
        username: username,
        email: email,
        password: password,
        roles: [_selectedRole],
      );

      if (mounted) {
        F1Theme.showSuccessSnackBar(context, '¡Registro exitoso! Ya puedes iniciar sesión.');
        // Navigate back to login screen
        Navigator.of(context).pushReplacementNamed('/login');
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
                // 3. Apple Liquid Glass card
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
                            color: F1Colors.mclaren.withOpacity(0.12),
                            border: Border.all(color: F1Colors.mclaren.withOpacity(0.3), width: 1.5),
                            boxShadow: [
                              BoxShadow(
                                color: F1Colors.mclaren.withOpacity(0.2),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person_add_alt_1,
                            size: 54,
                            color: F1Colors.highVisWhite,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Slanted F1 title
                      Text(
                        'CREAR PERFIL',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: F1Colors.highVisWhite,
                              letterSpacing: 2.0,
                              fontStyle: FontStyle.italic,
                              shadows: [
                                Shadow(
                                  color: F1Colors.mclaren.withOpacity(0.5),
                                  blurRadius: 10,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Regístrate en la red oficial de F1',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: F1Colors.telemetryGrey.withOpacity(0.8),
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 36),

                      // Username input
                      TextField(
                        controller: _usernameController,
                        style: const TextStyle(color: F1Colors.highVisWhite),
                        decoration: InputDecoration(
                          hintText: 'Nombre de usuario',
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
                            borderSide: const BorderSide(color: F1Colors.mclaren, width: 1.5),
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 18),

                      // Email input
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(color: F1Colors.highVisWhite),
                        decoration: InputDecoration(
                          hintText: 'Correo electrónico',
                          hintStyle: const TextStyle(color: F1Colors.telemetryGrey),
                          prefixIcon: const Icon(Icons.email, color: F1Colors.telemetryGrey),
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
                            borderSide: const BorderSide(color: F1Colors.mclaren, width: 1.5),
                          ),
                        ),
                        enabled: !_isLoading,
                      ),
                      const SizedBox(height: 18),

                      // Password input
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
                            borderSide: const BorderSide(color: F1Colors.mclaren, width: 1.5),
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

                      // Register button with glass effect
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
                          onPressed: _isLoading ? null : _handleSignup,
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
                                  'Registrarse',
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

                      // Link to Login
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            '¿Ya tienes cuenta? ',
                            style: TextStyle(color: F1Colors.telemetryGrey),
                          ),
                          GestureDetector(
                            onTap: () {
                              if (!_isLoading) {
                                Navigator.of(context).pushReplacementNamed('/login');
                              }
                            },
                            child: const Text(
                              'Inicia Sesión',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: F1Colors.red,
                              ),
                            ),
                          ),
                        ],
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
