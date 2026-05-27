import 'dart:ui';
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';

class F1Colors {
  // Core F1 colors
  static const Color red = Color(0xFFFF1801); // F1 Official Warm Red
  static const Color redDark = Color(0xFF9E0000);
  
  static const Color carbonBlack = Color(0xFF000000);
  static const Color carbonDark = Color(0xFF0E0E12);
  static const Color carbonGrey = Color(0xFF15151E);
  static const Color carbonLight = Color(0xFF1B1B26);
  
  static const Color highVisWhite = Color(0xFFFFFFFF);
  static const Color telemetryGrey = Color(0xFF8E8E93);
  
  // Glassmorphism transparent assets
  static const Color glassWhite = Color(0x1BFFFFFF);
  static const Color glassBorder = Color(0x28FFFFFF);

  // F1 Team livery colors
  static const Color ferrari = Color(0xFFED1131);
  static const Color redBull = Color(0xFF003773);
  static const Color mercedes = Color(0xFF00A19B);
  static const Color mercedesSilver = Color(0xFFC8CCCE);
  static const Color mclaren = Color(0xFFF47600);
  static const Color astonMartin = Color(0xFF037A68);
  static const Color alpine = Color(0xFF00A1E8);
  static const Color alpinePink = Color(0xFFF282B4);
  static const Color williams = Color(0xFF1868DB);
  static const Color racingBulls = Color(0xFF6C98FF);
  static const Color kickSauber = Color(0xFF01C00E);
  static const Color haas = Color(0xFFEB0A1E);
  static const Color haasGrey = Color(0xFF9C9FA2);
  
  static Color getTeamColor(String? teamName) {
    if (teamName == null || teamName.isEmpty) return telemetryGrey;
    final name = teamName.toLowerCase();
    if (name.contains('ferrari')) return ferrari;
    if (name.contains('red bull')) return redBull;
    if (name.contains('mercedes')) return mercedes;
    if (name.contains('mclaren')) return mclaren;
    if (name.contains('aston martin')) return astonMartin;
    if (name.contains('alpine')) return alpine;
    if (name.contains('williams')) return williams;
    if (name.contains('kick') || name.contains('sauber')) return kickSauber;
    if (name.contains('visa') || name.contains('cash') || name.contains('rb')) return racingBulls;
    if (name.contains('haas')) return haas;
    return carbonGrey;
  }
}

class F1Theme {
  // Sleek Liquid Glass card decoration
  static BoxDecoration glassCardDecoration({
    BorderRadius? borderRadius,
    Color? color,
  }) {
    return BoxDecoration(
      color: color ?? F1Colors.carbonGrey.withOpacity(0.70),
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: F1Colors.carbonBlack.withOpacity(0.50),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static ThemeData get themeData {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: F1Colors.red,
        primary: F1Colors.red,
        secondary: F1Colors.carbonGrey,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: F1Colors.carbonBlack,
      useMaterial3: true,
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    _showF1SnackBar(
      context: context,
      message: message,
      icon: Icons.check_circle_outline,
      accentColor: const Color(0xFF01C00E), // Kick Sauber / green for success
    );
  }

  static void showErrorSnackBar(BuildContext context, String message) {
    _showF1SnackBar(
      context: context,
      message: message,
      icon: Icons.error_outline,
      accentColor: F1Colors.red,
    );
  }

  static void showInfoSnackBar(BuildContext context, String message) {
    _showF1SnackBar(
      context: context,
      message: message,
      icon: Icons.info_outline,
      accentColor: const Color(0xFFFFCC00), // Yellow flag/warning color
    );
  }

  static void _showF1SnackBar({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color accentColor,
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: EdgeInsets.zero,
        duration: const Duration(seconds: 3),
        content: F1GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          borderRadius: BorderRadius.circular(16),
          color: F1Colors.carbonGrey.withOpacity(0.92),
          borderColor: accentColor,
          child: Row(
            children: [
              // LED Indicator / Glow Icon
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: accentColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              // Message
              Expanded(
                child: Text(
                  message.toUpperCase(),
                  style: const TextStyle(
                    color: F1Colors.highVisWhite,
                    fontSize: 11,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Telemetry border styling
              Container(
                width: 3,
                height: 24,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Custom painter for the gradient border of the glass card (Apple Liquid Glass)
class GlassBorderPainter extends CustomPainter {
  final double strokeWidth;
  final double radius;
  final Color? borderColor;

  GlassBorderPainter({required this.strokeWidth, required this.radius, this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final path = Path()..addRRect(rrect);

    final baseColor = borderColor ?? Colors.white;

    final paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          baseColor.withOpacity(0.35), // Shimmers with the team livery or white
          baseColor.withOpacity(0.12),
          Colors.transparent,
          (borderColor ?? Colors.black).withOpacity(0.18),
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(rect);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant GlassBorderPainter oldDelegate) {
    return oldDelegate.strokeWidth != strokeWidth || 
           oldDelegate.radius != radius || 
           oldDelegate.borderColor != borderColor;
  }
}

// Reusable glassmorphic card component with background blur and gradient border
class F1GlassCard extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final Color? color;
  final Color? borderColor;
  final Gradient? gradient;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;

  const F1GlassCard({
    super.key,
    required this.child,
    this.borderRadius,
    this.color,
    this.borderColor,
    this.gradient,
    this.blur = 15,
    this.padding,
    this.margin,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(24);
    double radiusValue = 24.0;
    if (radius.topLeft != Radius.zero) {
      radiusValue = radius.topLeft.x;
    }

    final cardGradient = gradient ?? LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        borderColor != null 
            ? borderColor!.withOpacity(0.12) 
            : Colors.white.withOpacity(0.04),
        F1Colors.carbonGrey.withOpacity(0.85),
      ],
      stops: const [0.0, 1.0],
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: cardGradient,
        boxShadow: [
          BoxShadow(
            color: F1Colors.carbonBlack.withOpacity(0.40),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
              child: Padding(
                padding: padding ?? const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: GlassBorderPainter(
                  strokeWidth: 1.2,
                  radius: radiusValue,
                  borderColor: borderColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// CustomPainter drawing and animating tyre maps and aero flows in Canvas
class TelemetryBackgroundPainter extends CustomPainter {
  final double progress;

  TelemetryBackgroundPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final double width = size.width;
    final double height = size.height;
    if (width == 0 || height == 0) return;

    // Fill base with carbon black
    final bgPaint = Paint()..color = F1Colors.carbonBlack;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final double angle = progress * 2.0 * math.pi;

    // Blob 1: Red F1 (Top-Left area, moving in oval path)
    final double b1x = width * 0.2 + (width * 0.1) * math.sin(angle);
    final double b1y = height * 0.25 + (height * 0.1) * math.cos(angle);
    final double b1Radius = width * 0.45 + 20 * math.sin(angle * 2);
    _drawBlob(canvas, Offset(b1x, b1y), b1Radius, F1Colors.red.withOpacity(0.12));

    // Blob 2: McLaren Orange (Bottom-Right area)
    final double b2x = width * 0.75 + (width * 0.12) * math.cos(angle * 0.8);
    final double b2y = height * 0.7 + (height * 0.1) * math.sin(angle * 1.1);
    final double b2Radius = width * 0.48 + 30 * math.cos(angle);
    _drawBlob(canvas, Offset(b2x, b2y), b2Radius, F1Colors.mclaren.withOpacity(0.10));

    // Blob 3: Petronas Green (Mid-Left area)
    final double b3x = width * 0.15 + (width * 0.08) * math.cos(angle * 1.2);
    final double b3y = height * 0.75 + (height * 0.12) * math.sin(angle * 0.9);
    final double b3Radius = width * 0.38 + 15 * math.sin(angle * 1.5);
    _drawBlob(canvas, Offset(b3x, b3y), b3Radius, F1Colors.mercedes.withOpacity(0.08));

    // Blob 4: Racing Bulls Blue (Mid-Right area)
    final double b4x = width * 0.8 - (width * 0.15) * math.sin(angle * 0.7);
    final double b4y = height * 0.2 + (height * 0.08) * math.cos(angle * 1.3);
    final double b4Radius = width * 0.42 + 25 * math.sin(angle);
    _drawBlob(canvas, Offset(b4x, b4y), b4Radius, F1Colors.racingBulls.withOpacity(0.09));
  }

  void _drawBlob(Canvas canvas, Offset center, double radius, Color color) {
    if (radius <= 0) return;
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withOpacity(0.4),
          color.withOpacity(0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 0.8, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant TelemetryBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// Consolidated telemetry animated background widget using a single controller
class F1TelemetryBackground extends StatefulWidget {
  final Widget child;

  const F1TelemetryBackground({super.key, required this.child});

  @override
  State<F1TelemetryBackground> createState() => _F1TelemetryBackgroundState();
}

class _F1TelemetryBackgroundState extends State<F1TelemetryBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: TelemetryBackgroundPainter(
                  progress: _controller.value,
                ),
              );
            },
          ),
        ),
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

// Steering wheel style Team telemetry badge with cut-off corners and breathing LED glow
class F1TeamTelemetryBadge extends StatefulWidget {
  final String teamName;

  const F1TeamTelemetryBadge({super.key, required this.teamName});

  @override
  State<F1TeamTelemetryBadge> createState() => _F1TeamTelemetryBadgeState();
}

class _F1TeamTelemetryBadgeState extends State<F1TeamTelemetryBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 2.0, end: 10.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = F1Colors.getTeamColor(widget.teamName);
    
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: ShapeDecoration(
            color: F1Colors.carbonDark.withOpacity(0.85),
            shape: BeveledRectangleBorder(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                bottomRight: Radius.circular(8),
              ),
              side: BorderSide(
                color: teamColor.withOpacity(0.3),
                width: 1.0,
              ),
            ),
            shadows: [
              BoxShadow(
                color: teamColor.withOpacity(0.05),
                blurRadius: 4,
                spreadRadius: 0.5,
              )
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Glowing Breathing LED Indicator
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: teamColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: teamColor,
                      blurRadius: _glowAnimation.value,
                      spreadRadius: _glowAnimation.value / 3.5,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Team Name in telemetry monospace style
              Text(
                widget.teamName.toUpperCase(),
                style: const TextStyle(
                  color: F1Colors.highVisWhite,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Live telemetry pulsing indicator badge
class F1LiveBadge extends StatefulWidget {
  const F1LiveBadge({super.key});

  @override
  State<F1LiveBadge> createState() => _F1LiveBadgeState();
}

class _F1LiveBadgeState extends State<F1LiveBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: F1Colors.carbonDark.withOpacity(0.95),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: F1Colors.red.withOpacity(0.6),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _pulseAnimation.value,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: F1Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: F1Colors.red,
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
          const Text(
            'NEW',
            style: TextStyle(
              color: F1Colors.highVisWhite,
              fontFamily: 'monospace',
              fontSize: 8,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

// Stateful F1 telemetry HUD panel overlaying the post image
class F1TelemetryHUD extends StatefulWidget {
  final String? teamName;
  final String? pilotName;
  final int seed;

  const F1TelemetryHUD({
    super.key,
    this.teamName,
    this.pilotName,
    required this.seed,
  });

  @override
  State<F1TelemetryHUD> createState() => _F1TelemetryHUDState();
}

class _F1TelemetryHUDState extends State<F1TelemetryHUD> {
  late int speed;
  late int rpm;
  late double latG;
  late double lonG;
  late int gear;
  late bool drsActive;
  Timer? _timer;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    // Initialize base values based on seed
    final s = widget.seed;
    speed = 280 + (s % 60);
    rpm = 10500 + (s % 3000);
    gear = 5 + (s % 4);
    drsActive = (s % 3) == 0;
    latG = 2.5 + (s % 30) / 10.0;
    lonG = -2.0 + (s % 40) / 10.0;

    // Start a timer to fluctuate telemetry slightly
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted) return;
      setState(() {
        speed = (speed + _random.nextInt(5) - 2).clamp(250, 360);
        rpm = (rpm + _random.nextInt(300) - 150).clamp(9000, 14000);
        latG = (latG + (_random.nextDouble() * 0.4 - 0.2)).clamp(1.0, 6.0);
        lonG = (lonG + (_random.nextDouble() * 0.4 - 0.2)).clamp(-5.0, 3.0);
        // Occasionally trigger a brief DRS state switch or gear change
        if (_random.nextDouble() < 0.05) {
          gear = (gear + (_random.nextBool() ? 1 : -1)).clamp(4, 8);
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teamColor = F1Colors.getTeamColor(widget.teamName);
    
    // Sector status colors: Purple (fastest), Green (personal best), Yellow (slow)
    final sec1Color = widget.seed % 3 == 0 ? const Color(0xFFB15EFF) : const Color(0xFF01C00E);
    final sec2Color = widget.seed % 3 == 1 ? const Color(0xFFB15EFF) : const Color(0xFFFFCC00);
    final sec3Color = widget.seed % 3 == 2 ? const Color(0xFFB15EFF) : const Color(0xFF01C00E);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            // Center HUD Crosshair Grid
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: HUDGridPainter(lineColor: teamColor.withOpacity(0.12)),
                ),
              ),
            ),
            
            // Top Left: Speed, RPM & Gear
            Positioned(
              top: 10,
              left: 10,
              child: _buildGlassTelemetryPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$speed',
                          style: TextStyle(
                            color: teamColor,
                            fontFamily: 'monospace',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 2),
                        const Text(
                          'KM/H',
                          style: TextStyle(
                            color: F1Colors.telemetryGrey,
                            fontFamily: 'monospace',
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'RPM: ${rpm.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                      style: const TextStyle(
                        color: F1Colors.highVisWhite,
                        fontFamily: 'monospace',
                        fontSize: 8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text(
                          'GEAR: ',
                          style: TextStyle(color: F1Colors.telemetryGrey, fontFamily: 'monospace', fontSize: 8),
                        ),
                        Text(
                          '$gear',
                          style: const TextStyle(color: F1Colors.highVisWhite, fontFamily: 'monospace', fontSize: 8, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Top Right: DRS & Sector Times
            Positioned(
              top: 10,
              right: 10,
              child: _buildGlassTelemetryPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: drsActive ? const Color(0xFF01C00E).withOpacity(0.2) : Colors.black26,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: drsActive ? const Color(0xFF01C00E).withOpacity(0.5) : Colors.white10,
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        drsActive ? 'DRS: ACTIVE' : 'DRS: INACTIVE',
                        style: TextStyle(
                          color: drsActive ? const Color(0xFF01C00E) : F1Colors.telemetryGrey,
                          fontFamily: 'monospace',
                          fontSize: 7,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text('S1 ', style: TextStyle(color: F1Colors.telemetryGrey, fontFamily: 'monospace', fontSize: 7)),
                        Text('27.${(200 + widget.seed % 700)}s', style: TextStyle(color: sec1Color, fontFamily: 'monospace', fontSize: 7, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('S2 ', style: TextStyle(color: F1Colors.telemetryGrey, fontFamily: 'monospace', fontSize: 7)),
                        Text('32.${(100 + widget.seed % 800)}s', style: TextStyle(color: sec2Color, fontFamily: 'monospace', fontSize: 7, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Left: G-Force Meter HUD
            Positioned(
              bottom: 10,
              left: 10,
              child: _buildGlassTelemetryPanel(
                child: Row(
                  children: [
                    // G-Force Coordinate visualization
                    CustomPaint(
                      size: const Size(20, 20),
                      painter: GForceIndicatorPainter(latG: latG, lonG: lonG, accentColor: teamColor),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'LAT G: ${latG.toStringAsFixed(1)}G',
                          style: const TextStyle(
                            color: F1Colors.highVisWhite,
                            fontFamily: 'monospace',
                            fontSize: 7,
                          ),
                        ),
                        Text(
                          'LON G: ${lonG.toStringAsFixed(1)}G',
                          style: const TextStyle(
                            color: F1Colors.highVisWhite,
                            fontFamily: 'monospace',
                            fontSize: 7,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Bottom Right: Aero & Brake efficiency + Battery / ERS
            Positioned(
              bottom: 10,
              right: 10,
              child: _buildGlassTelemetryPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ERS bar (Simulated F1 energy recovery system)
                    Row(
                      children: [
                        const Text(
                          'ERS ',
                          style: TextStyle(color: F1Colors.telemetryGrey, fontFamily: 'monospace', fontSize: 7),
                        ),
                        Container(
                          width: 36,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (0.3 + (widget.seed % 7) / 10.0).clamp(0.0, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFCC00),
                                borderRadius: BorderRadius.circular(1.5),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'SEC 3: 19.${(100 + widget.seed % 400)}s',
                      style: TextStyle(
                        color: sec3Color,
                        fontFamily: 'monospace',
                        fontSize: 7,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    // Team engineering code name
                    Text(
                      'CHASSIS M-${(40 + widget.seed % 20)}',
                      style: TextStyle(
                        color: teamColor.withOpacity(0.7),
                        fontFamily: 'monospace',
                        fontSize: 6,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildGlassTelemetryPanel({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: F1Colors.carbonBlack.withOpacity(0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 0.6,
        ),
      ),
      child: child,
    );
  }
}

// Painter for drawing subtle telemetry monitor camera grids
class HUDGridPainter extends CustomPainter {
  final Color lineColor;

  HUDGridPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.5;

    final double w = size.width;
    final double h = size.height;
    final double cx = w / 2;
    final double cy = h / 2;

    // Draw central crosshair tick marks
    canvas.drawLine(Offset(cx - 15, cy), Offset(cx - 5, cy), paint);
    canvas.drawLine(Offset(cx + 5, cy), Offset(cx + 15, cy), paint);
    canvas.drawLine(Offset(cx, cy - 15), Offset(cx, cy - 5), paint);
    canvas.drawLine(Offset(cx, cy + 5), Offset(cx, cy + 15), paint);

    // Draw corner brackets
    const double bracketSize = 10.0;
    // Top-Left
    canvas.drawLine(const Offset(5, 5), const Offset(5 + bracketSize, 5), paint);
    canvas.drawLine(const Offset(5, 5), const Offset(5, 5 + bracketSize), paint);
    // Top-Right
    canvas.drawLine(Offset(w - 5, 5), Offset(w - 5 - bracketSize, 5), paint);
    canvas.drawLine(Offset(w - 5, 5), Offset(w - 5, 5 + bracketSize), paint);
    // Bottom-Left
    canvas.drawLine(Offset(5, h - 5), Offset(5 + bracketSize, h - 5), paint);
    canvas.drawLine(Offset(5, h - 5), Offset(5, h - 5 - bracketSize), paint);
    // Bottom-Right
    canvas.drawLine(Offset(w - 5, h - 5), Offset(w - 5 - bracketSize, h - 5), paint);
    canvas.drawLine(Offset(w - 5, h - 5), Offset(w - 5, h - 5 - bracketSize), paint);
  }

  @override
  bool shouldRepaint(covariant HUDGridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor;
  }
}

// Painter for drawing the live G-Force circle plot
class GForceIndicatorPainter extends CustomPainter {
  final double latG;
  final double lonG;
  final Color accentColor;

  GForceIndicatorPainter({required this.latG, required this.lonG, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final double r = size.width / 2;
    final paint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Draw grid circle
    canvas.drawCircle(Offset(r, r), r, paint);
    canvas.drawCircle(Offset(r, r), r / 2, paint);
    // Draw crosshair axes
    canvas.drawLine(Offset(0, r), Offset(size.width, r), paint);
    canvas.drawLine(Offset(r, 0), Offset(r, size.height), paint);

    // Map lateral and longitudinal G-Force to the circle coordinates
    // Assuming max G-force is 6.0G
    final double maxG = 6.0;
    // Map latG and lonG: center is r, coordinate goes in range [-r, r]
    final double dx = (latG / maxG * r).clamp(-r, r);
    final double dy = (-lonG / maxG * r).clamp(-r, r);

    // Draw the dot
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(r + dx, r + dy), 2.0, dotPaint);

    // Draw indicator line from center to dot
    final tailPaint = Paint()
      ..color = accentColor.withOpacity(0.4)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(r, r), Offset(r + dx, r + dy), tailPaint);
  }

  @override
  bool shouldRepaint(covariant GForceIndicatorPainter oldDelegate) {
    return oldDelegate.latG != latG || oldDelegate.lonG != lonG || oldDelegate.accentColor != accentColor;
  }
}
