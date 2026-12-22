import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorSchemeSeed: const Color(0xFF6C9BFF),
  );
  return base.copyWith(
    textTheme: GoogleFonts.outfitTextTheme(base.textTheme),
    scaffoldBackgroundColor: Colors.transparent,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.black.withValues(alpha: 0.28),
      indicatorColor: Colors.white.withValues(alpha: 0.18),
      labelTextStyle: WidgetStatePropertyAll(
        GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    ),
  );
}

/// Background gradient for the current conditions.
List<Color> gradientFor(int code, bool isDay) {
  if (!isDay) return const [Color(0xFF0B1026), Color(0xFF1B2447)];
  if (code >= 95) return const [Color(0xFF1A1A2E), Color(0xFF3B2F5C)];
  if ((code >= 71 && code <= 77) || code == 85 || code == 86) {
    return const [Color(0xFF3A4A66), Color(0xFF6B7F9E)];
  }
  if ((code >= 51 && code <= 67) || (code >= 80 && code <= 82)) {
    return const [Color(0xFF1B2B3F), Color(0xFF334B66)];
  }
  if (code == 45 || code == 48 || code == 3) {
    return const [Color(0xFF2B3445), Color(0xFF4A5568)];
  }
  return const [Color(0xFF123C85), Color(0xFF2E7BD6)];
}

/// Frosted-glass card.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: child,
          ),
        ),
      );
}

String fmtTemp(double c, bool f) => '${(f ? c * 9 / 5 + 32 : c).round()}°';
