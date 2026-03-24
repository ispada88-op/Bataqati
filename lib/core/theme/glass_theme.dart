import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui';

/// Apple Liquid Glass Design System
/// Implements transparency, depth, and Glassmorphism following Apple HIG
class GlassTheme {
  // === Glass Colors ===
  static const Color glassWhite = Color(0xFFFFFFFF);
  static const Color glassLight = Color(0xFFF5F5F7);
  static const Color glassMedium = Color(0xFFE8E8ED);
  
  // Glass Effects
  static const Color glassTintLight = Color(0x0AFFFFFF);
  static const Color glassTintDark = Color(0x14FFFFFF);
  
  // Glass Shadows
  static const Color glassShadowLight = Color(0x1A000000);
  static const Color glassShadowMedium = Color(0x33000000);
  
  // Primary Colors (Apple-inspired)
  static const Color primaryBlue = Color(0xFF007AFF);
  static const Color primaryGreen = Color(0xFF34C759);
  static const Color primaryOrange = Color(0xFFFF9500);
  static const Color primaryRed = Color(0xFFFF3B30);
  static const Color primaryPurple = Color(0xFFAF52DE);
  static const Color primaryPink = Color(0xFFFF2D55);
  
  // Gradients for glass cards
  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x08FFFFFF),
      Color(0x03FFFFFF),
    ],
  );

  static const LinearGradient glassGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x14FFFFFF),
      Color(0x0AFFFFFF),
    ],
  );
  
  // Card-specific gradients
  static const List<Color> cardGradient1 = [
    Color(0xFF667eea),
    Color(0xFF764ba2),
  ];
  
  static const List<Color> cardGradient2 = [
    Color(0xFF11998e),
    Color(0xFF38ef7d),
  ];
  
  static const List<Color> cardGradient3 = [
    Color(0xFFf093fb),
    Color(0xFFf5576c),
  ];
  
  static const List<Color> cardGradient4 = [
    Color(0xFF4facfe),
    Color(0xFF00f2fe),
  ];
  
  // === Spacing System (8pt Grid) ===
  static const double spaceXXS = 4.0;
  static const double spaceXS = 8.0;
  static const double spaceS = 12.0;
  static const double spaceM = 16.0;
  static const double spaceL = 24.0;
  static const double spaceXL = 32.0;
  static const double spaceXXL = 48.0;
  
  // === Border Radius ===
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 28.0;
  
  // === Animation Durations ===
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  
  // === System UI Overlay Styles ===
  static final SystemUiOverlayStyle lightSystemUI = SystemUiOverlayStyle.dark;
  static final SystemUiOverlayStyle darkSystemUI = SystemUiOverlayStyle.light;
  
  // === Scaffold Background Colors ===
  static const Color scaffoldLight = Color(0xFFF2F2F7);
  static const Color scaffoldDark = Color(0xFF000000);
  
  // === Light Theme ===
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: const Color(0xFFF2F2F7),
    colorScheme: const ColorScheme.light(
      primary: primaryBlue,
      secondary: primaryGreen,
      surface: glassWhite,
      error: primaryRed,
    ),
    fontFamily: '.SF Pro Text',
    textTheme: _buildTextTheme(Brightness.light),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.light,
      primaryColor: primaryBlue,
    ),
  );
  
  // === Dark Theme ===
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primaryBlue,
    scaffoldBackgroundColor: const Color(0xFF000000),
    colorScheme: const ColorScheme.dark(
      primary: primaryBlue,
      secondary: primaryGreen,
      surface: Color(0xFF1C1C1E),
      error: primaryRed,
    ),
    fontFamily: '.SF Pro Text',
    textTheme: _buildTextTheme(Brightness.dark),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.dark,
      primaryColor: primaryBlue,
    ),
  );
  
  static TextTheme _buildTextTheme(Brightness brightness) {
    final Color textColor = brightness == Brightness.light 
      ? const Color(0xFF1C1C1E) 
      : const Color(0xFFFFFFFF);
    final Color secondaryTextColor = brightness == Brightness.light 
      ? const Color(0xFF8E8E93) 
      : const Color(0xFF8E8E93);
    
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        color: textColor,
        letterSpacing: -0.5,
      ),
      displayMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textColor,
        letterSpacing: -0.3,
      ),
      displaySmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.normal,
        color: textColor,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.normal,
        color: secondaryTextColor,
      ),
      labelLarge: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
        letterSpacing: -0.08,
      ),
      labelMedium: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
        letterSpacing: 0.06,
      ),
    );
  }
}

/// Glass Effect Widget with blur and transparency
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow>? boxShadow;
  final Gradient? gradient;
  
  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 20.0,
    this.opacity = 0.15,
    this.borderRadius = 20.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderColor,
    this.borderWidth = 0.5,
    this.boxShadow,
    this.gradient,
  });
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow ?? [
          BoxShadow(
            color: isDark 
              ? Colors.black.withValues(alpha: 0.3)
              : Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              gradient: gradient ?? (isDark 
                ? GlassTheme.glassGradientDark 
                : GlassTheme.glassGradient),
              border: Border.all(
                color: borderColor ?? (isDark 
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.5)),
                width: borderWidth,
              ),
              color: isDark 
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.white.withValues(alpha: opacity),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Shimmer loading effect for glass cards
class GlassShimmer extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;
  
  const GlassShimmer({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 20.0,
  });
  
  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade100,
            Colors.grey.shade300,
          ],
        ),
      ),
    );
  }
}
