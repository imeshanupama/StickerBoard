import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  AppTheme._();

  // ─── Brand Colors ────────────────────────────────────────────────────────
  static const Color amber         = Color(0xFFF59E0B);
  static const Color amberLight    = Color(0xFFFBBF24);
  static const Color amberDark     = Color(0xFFD97706);
  static const Color amber100      = Color(0xFFFEF3C7);

  static const Color surface       = Color(0xFF0F0F0F);
  static const Color surfaceCard   = Color(0xFF1A1A1A);
  static const Color surfaceHigh   = Color(0xFF252525);
  static const Color surfaceBorder = Color(0xFF333333);

  static const Color onSurface     = Color(0xFFF5F5F5);
  static const Color onSurfaceMid  = Color(0xFFAAAAAA);
  static const Color onSurfaceLow  = Color(0xFF666666);

  static const Color success       = Color(0xFF10B981);
  static const Color error         = Color(0xFFEF4444);
  static const Color info          = Color(0xFF3B82F6);

  // ─── Gradients ───────────────────────────────────────────────────────────
  static const LinearGradient amberGradient = LinearGradient(
    colors: [amber, amberDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E1E), Color(0xFF141414)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0A0A0A), Color(0xFF111111), Color(0xFF0D0D0D)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ─── Typography ──────────────────────────────────────────────────────────
  static TextTheme get _textTheme => TextTheme(
    displayLarge:  GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w700, color: onSurface),
    displayMedium: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700, color: onSurface),
    displaySmall:  GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w600, color: onSurface),
    headlineLarge: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w600, color: onSurface),
    headlineMedium:GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: onSurface),
    headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: onSurface),
    titleLarge:    GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: onSurface),
    titleMedium:   GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: onSurface),
    titleSmall:    GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: onSurfaceMid),
    bodyLarge:     GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: onSurface),
    bodyMedium:    GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: onSurface),
    bodySmall:     GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: onSurfaceMid),
    labelLarge:    GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: onSurface),
    labelMedium:   GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: onSurface),
    labelSmall:    GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500, color: onSurfaceMid),
  );

  // Sinhala text style
  static TextStyle sinhalaStyle({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w400,
    Color color = onSurface,
  }) =>
      TextStyle(
        fontFamily: 'NotoSansSinhala',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
      );

  // ─── Dark Theme ──────────────────────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: const ColorScheme.dark(
          primary:   amber,
          onPrimary: Color(0xFF1A0F00),
          secondary: amberLight,
          onSecondary: Color(0xFF1A0F00),
          surface:   surfaceCard,
          onSurface: onSurface,
          error:     error,
          outline:   surfaceBorder,
        ),
        scaffoldBackgroundColor: surface,
        textTheme: _textTheme,
        iconTheme: const IconThemeData(color: onSurface, size: 24),

        // AppBar
        appBarTheme: AppBarTheme(
          backgroundColor: surface,
          elevation: 0,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: onSurface,
          ),
          iconTheme: const IconThemeData(color: onSurface),
        ),

        // Bottom Navigation
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: surfaceCard,
          indicatorColor: amber.withValues(alpha: 0.2),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: amber, size: 24);
            }
            return const IconThemeData(color: onSurfaceLow, size: 24);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: amber);
            }
            return GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: onSurfaceLow);
          }),
        ),

        // Cards
        cardTheme: CardThemeData(
          color: surfaceCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: surfaceBorder, width: 1),
          ),
        ),

        // ElevatedButton
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: amber,
            foregroundColor: const Color(0xFF1A0F00),
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),

        // OutlinedButton
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: amber,
            side: const BorderSide(color: amber, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),

        // TextButton
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: amber,
            textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),

        // Input fields
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceHigh,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: surfaceBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: surfaceBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: amber, width: 1.5),
          ),
          hintStyle: GoogleFonts.inter(fontSize: 14, color: onSurfaceLow),
          labelStyle: GoogleFonts.inter(fontSize: 14, color: onSurfaceMid),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),

        // Chip
        chipTheme: ChipThemeData(
          backgroundColor: surfaceHigh,
          selectedColor: amber.withValues(alpha: 0.2),
          labelStyle: GoogleFonts.inter(fontSize: 13, color: onSurface),
          side: const BorderSide(color: surfaceBorder),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),

        // Divider
        dividerTheme: const DividerThemeData(
          color: surfaceBorder,
          thickness: 1,
          space: 1,
        ),

        // SnackBar
        snackBarTheme: SnackBarThemeData(
          backgroundColor: surfaceHigh,
          contentTextStyle: GoogleFonts.inter(fontSize: 14, color: onSurface),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),

        // BottomSheet
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: surfaceCard,
          modalBackgroundColor: surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
        ),
      );
}

// ─── Shared Decoration Helpers ────────────────────────────────────────────────
class AppDecorations {
  AppDecorations._();

  static BoxDecoration card({double radius = 16, bool hasBorder = true}) =>
      BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(radius),
        border: hasBorder ? Border.all(color: AppTheme.surfaceBorder) : null,
      );

  static BoxDecoration glassCard({double radius = 16}) => BoxDecoration(
        color: AppTheme.surfaceHigh.withOpacity(0.8),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppTheme.surfaceBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static BoxDecoration amberGlow({double radius = 12}) => BoxDecoration(
        gradient: AppTheme.amberGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppTheme.amber.withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      );
}
