import 'package:flutter/material.dart';

class AppTheme {
  // Primary Colors - Dark Slate/Navy untuk keselamatan & profesionalisme
  static const Color primarySlate = Color(0xFF1E293B);
  static const Color darkSlate = Color(0xFF0F172A);
  static const Color slateLight = Color(0xFF334155);
  
  // Accent Colors - Amber/Kuning untuk CTA & alert keselamatan jalan
  static const Color safetyAmber = Color(0xFFF59E0B);
  static const Color amberLight = Color(0xFFFBBF24);
  static const Color amberDark = Color(0xFFD97706);
  
  // Modern Bright Colors - Untuk desain cerah dan modern
  static const Color modernBlue = Color(0xFF3B82F6);
  static const Color modernBlueLighter = Color(0xFF60A5FA);
  static const Color modernBlueLight = Color(0xFFDCEEFF);
  static const Color modernPurple = Color(0xFF8B5CF6);
  static const Color modernPurpleLight = Color(0xFFEDE9FE);
  static const Color modernPink = Color(0xFFEC4899);
  static const Color modernPinkLight = Color(0xFFFCE7F3);
  static const Color modernOrange = Color(0xFFF97316);
  static const Color modernOrangeLight = Color(0xFFFFEDD5);
  static const Color modernTeal = Color(0xFF14B8A6);
  static const Color modernTealLight = Color(0xFFCCFBF1);
  static const Color modernGreen = Color(0xFF10B981);
  static const Color modernGreenLight = Color(0xFFD1FAE5);
  
  // Surface & Background
  static const Color surfaceBg = Color(0xFFF8FAFC);
  static const Color surfaceWhite = Colors.white;
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textLight = Color(0xFF94A3B8);
  
  // Status Colors dengan ikon
  static const Color statusDoneBg = Color(0xFFDCFCE7);
  static const Color statusDoneText = Color(0xFF15803D);
  static const Color statusDoneIcon = Color(0xFF16A34A);
  
  static const Color statusProcessBg = Color(0xFFDBEAFE);
  static const Color statusProcessText = Color(0xFF1D4ED8);
  static const Color statusProcessIcon = Color(0xFF2563EB);
  
  static const Color statusWaitBg = Color(0xFFFEF3C7);
  static const Color statusWaitText = Color(0xFFB45309);
  static const Color statusWaitIcon = Color(0xFFF59E0B);

  // Gradient untuk header & background
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [darkSlate, primarySlate],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient amberGradient = LinearGradient(
    colors: [amberDark, safetyAmber, amberLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Modern Bright Gradients
  static const LinearGradient modernGradient1 = LinearGradient(
    colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient modernGradient2 = LinearGradient(
    colors: [Color(0xFFF093FB), Color(0xFFF5576C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient modernGradient3 = LinearGradient(
    colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient modernGradient4 = LinearGradient(
    colors: [Color(0xFFFD746C), Color(0xFFFF9068)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient modernGradient5 = LinearGradient(
    colors: [Color(0xFF43E97B), Color(0xFF38F9D7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient modernLoginGradient = LinearGradient(
    colors: [
      Color(0xFFFFEFBA),
      Color(0xFFFFFFFF),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient modernHomeGradient = LinearGradient(
    colors: [
      Color(0xFF667EEA),
      Color(0xFF764BA2),
      Color(0xFFF093FB),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: surfaceBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySlate,
        primary: primarySlate,
        secondary: safetyAmber,
        surface: surfaceWhite,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primarySlate,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceWhite,
        elevation: 0,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: borderLight, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderLight, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderLight, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primarySlate, width: 2),
        ),
        labelStyle: const TextStyle(
          color: textSecondary,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        hintStyle: const TextStyle(
          color: textMuted,
          fontSize: 14,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: safetyAmber,
          foregroundColor: primarySlate,
          elevation: 0,
          shadowColor: Colors.black.withOpacity(0.15),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.3,
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primarySlate,
          side: const BorderSide(color: borderMedium, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Helper method untuk shadow cards yang lebih modern
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.02),
          blurRadius: 4,
          offset: const Offset(0, 1),
        ),
      ];

  // Helper untuk status badge dengan ikon
  static Widget statusBadge(String status, {bool withIcon = true}) {
    Color bg, fg;
    IconData? icon;

    switch (status) {
      case 'Selesai':
        bg = statusDoneBg;
        fg = statusDoneText;
        icon = Icons.check_circle;
        break;
      case 'Diproses':
        bg = statusProcessBg;
        fg = statusProcessText;
        icon = Icons.autorenew_rounded;
        break;
      default: // Menunggu
        bg = statusWaitBg;
        fg = statusWaitText;
        icon = Icons.schedule;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (withIcon && icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}