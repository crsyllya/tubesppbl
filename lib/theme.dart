import 'package:flutter/material.dart';

// =============================================================================
// EventEast Design System — Modern Color Theme
// =============================================================================
// Architecture: Clean separation of raw palette → semantic tokens → ThemeData
// Usage: wrap MaterialApp with Theme(data: AppTheme.light, child: ...)
// =============================================================================

// -----------------------------------------------------------------------------
// RAW COLOR PALETTE
// The single source of truth for every hex value in the app.
// Never use these directly in widgets — always go through AppColors tokens.
// -----------------------------------------------------------------------------
abstract class _Palette {
  // Blue ramp — brand identity
  static const blue900 = Color(0xFF0F1B4D); // midnight navy (sidebar bg)
  static const blue800 = Color(0xFF1A3299); // royal blue (sidebar active, headers)
  static const blue600 = Color(0xFF2D50E0); // vivid blue (primary buttons, CTAs)
  static const blue400 = Color(0xFF5B7FFF); // soft blue (icons, secondary buttons)
  static const blue50  = Color(0xFFEBF0FF); // blue tint (chips, selected bg)

  // Green ramp — success / approved
  static const green600 = Color(0xFF0FCB85); // emerald (approved badge, active)
  static const green50  = Color(0xFFE8F8F2); // green tint (approved chip bg)
  static const green900 = Color(0xFF064D32); // green text on tint

  // Red ramp — error / rejected
  static const red600 = Color(0xFFFF5252); // coral red (rejected badge)
  static const red50  = Color(0xFFFFF0F0); // red tint (rejected chip bg)
  static const red900 = Color(0xFF7A1818); // red text on tint

  // Amber ramp — warning / pending
  static const amber600 = Color(0xFFFFB020); // warm amber (pending badge)
  static const amber50  = Color(0xFFFFF8E8); // amber tint (pending chip bg)
  static const amber900 = Color(0xFF5A3800); // amber text on tint

  // Neutral ramp — text & surfaces
  static const neutral950 = Color(0xFF111627); // headings / high-contrast text
  static const neutral700 = Color(0xFF3D4466); // body text
  static const neutral400 = Color(0xFF9BA3BE); // muted / placeholder
  static const neutral100 = Color(0xFFE8EAF2); // border default
  static const neutral50  = Color(0xFFF5F6FA); // page background
  static const white      = Color(0xFFFFFFFF); // card surface

  // Genre / category badge accent colors
  static const purple50  = Color(0xFFF0EBFF);
  static const purple800 = Color(0xFF5211A8);
  static const teal50    = Color(0xFFE8F5FF);
  static const teal800   = Color(0xFF0A4A7A);
  static const violet50  = Color(0xFFF5EBF8);
  static const violet800 = Color(0xFF6A1A8A);
}

// -----------------------------------------------------------------------------
// SEMANTIC COLOR TOKENS
// Use these everywhere in the UI. They describe purpose, not appearance.
// -----------------------------------------------------------------------------
abstract class AppColors {
  // ── Brand / Primary ──────────────────────────────────────────────────────
  /// Sidebar background, deepest brand layer
  static const primaryDeep  = _Palette.blue900;
  /// Active nav items, section headers
  static const primaryDark  = _Palette.blue800;
  /// Primary buttons, CTAs, links
  static const primaryMain  = _Palette.blue600;
  /// Secondary icon tint, disabled primary
  static const primaryLight = _Palette.blue400;
  /// Selected chip/tab backgrounds, info-tinted surfaces
  static const primaryTint  = _Palette.blue50;

  // ── Semantic — Success / Approved ────────────────────────────────────────
  static const successMain = _Palette.green600;
  static const successTint = _Palette.green50;
  static const successText = _Palette.green900;

  // ── Semantic — Error / Rejected ──────────────────────────────────────────
  static const errorMain = _Palette.red600;
  static const errorTint = _Palette.red50;
  static const errorText = _Palette.red900;

  // ── Semantic — Warning / Pending ─────────────────────────────────────────
  static const warningMain = _Palette.amber600;
  static const warningTint = _Palette.amber50;
  static const warningText = _Palette.amber900;

  // ── Surface & Background ─────────────────────────────────────────────────
  /// App page scaffold background
  static const surfacePage = _Palette.neutral50;
  /// Card, dialog, modal surfaces
  static const surfaceCard = _Palette.white;
  /// Sidebar / nav panel
  static const surfaceSidebar = _Palette.blue900;

  // ── Border ───────────────────────────────────────────────────────────────
  static const borderDefault = _Palette.neutral100;
  static const borderStrong  = _Palette.neutral400;

  // ── Text ─────────────────────────────────────────────────────────────────
  static const textHeading = _Palette.neutral950;
  static const textBody    = _Palette.neutral700;
  static const textMuted   = _Palette.neutral400;
  static const textOnDark  = _Palette.white;
  static const textOnPrimary = _Palette.white;
  static const textLink    = _Palette.blue600;

  // ── Genre Badge Palette ───────────────────────────────────────────────────
  static const genreRock    = (bg: _Palette.blue50,   text: _Palette.blue800);
  static const genreJazz    = (bg: _Palette.purple50,  text: _Palette.purple800);
  static const genreIndie   = (bg: _Palette.green50,   text: _Palette.green900);
  static const genreDJ      = (bg: _Palette.amber50,   text: _Palette.amber900);
  static const genrePop     = (bg: _Palette.red50,     text: _Palette.red900);
  static const genreFestival= (bg: _Palette.teal50,    text: _Palette.teal800);
  static const genreShowcase= (bg: _Palette.violet50,  text: _Palette.violet800);

  // ── Sidebar Nav Text ─────────────────────────────────────────────────────
  static const navItemDefault = Color(0xFFB0BDE8); // unselected nav label
  static const navItemActive  = _Palette.white;    // selected nav label

  // ── Shadow & Elevation ────────────────────────────────────────────────────
  static const shadowColor = Color(0x142D50E0); // blue-tinted shadow at 8% opacity

  // ── Divider ───────────────────────────────────────────────────────────────
  static const divider = _Palette.neutral100;
}

// -----------------------------------------------------------------------------
// TEXT STYLES
// A strict type hierarchy — consistent across the entire app.
// -----------------------------------------------------------------------------
abstract class AppTextStyles {
  static const _base = TextStyle(
    fontFamily: 'Inter',    // swap to 'Plus Jakarta Sans' if added to pubspec
    color: AppColors.textBody,
    height: 1.5,
    letterSpacing: 0,
  );

  // Display / Brand
  static final brandLogo = _base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    color: AppColors.textOnDark,
    letterSpacing: -0.5,
  );

  // Headings
  static final h1 = _base.copyWith(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textHeading, letterSpacing: -0.3);
  static final h2 = _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textHeading, letterSpacing: -0.2);
  static final h3 = _base.copyWith(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textHeading);
  static final h4 = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textHeading);

  // Stat card values (large numbers on dashboards)
  static final statValue = _base.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.textHeading,
    letterSpacing: -0.5,
  );
  static final statLabel = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted, letterSpacing: 0.04);
  static final statTrend = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600);

  // Body
  static final bodyLarge  = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w400);
  static final body       = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400);
  static final bodySmall  = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400);
  static final caption    = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textMuted);

  // Labels & chips
  static final labelLarge  = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
  static final label       = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600);
  static final labelSmall  = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.03);

  // Table
  static final tableHeader = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textMuted, letterSpacing: 0.05);
  static final tableCell   = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400);

  // Button
  static final buttonLarge = _base.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary, letterSpacing: 0.02);
  static final button      = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary, letterSpacing: 0.02);

  // Nav
  static final navLabel = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.navItemDefault);
  static final navLabelActive = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.navItemActive);
}

// -----------------------------------------------------------------------------
// SPACING & SHAPE CONSTANTS
// -----------------------------------------------------------------------------
abstract class AppSpacing {
  static const xs  = 4.0;
  static const sm  = 8.0;
  static const md  = 12.0;
  static const lg  = 16.0;
  static const xl  = 20.0;
  static const xl2 = 24.0;
  static const xl3 = 32.0;
  static const xl4 = 48.0;

  // Card / Component padding
  static const cardPadding = EdgeInsets.all(16);
  static const cardPaddingH = EdgeInsets.symmetric(horizontal: 16, vertical: 12);
  static const sectionPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 16);
}

abstract class AppRadius {
  static const sm   = Radius.circular(6);
  static const md   = Radius.circular(10);
  static const lg   = Radius.circular(14);
  static const xl   = Radius.circular(20);
  static const pill = Radius.circular(100);

  static const smBorderRadius  = BorderRadius.all(sm);
  static const mdBorderRadius  = BorderRadius.all(md);
  static const lgBorderRadius  = BorderRadius.all(lg);
  static const pillBorderRadius = BorderRadius.all(pill);
}

// -----------------------------------------------------------------------------
// SHADOW SYSTEM
// Replaces harsh elevation with subtle blue-tinted shadows.
// -----------------------------------------------------------------------------
abstract class AppShadows {
  /// Flat card — almost imperceptible lift
  static const card = [
    BoxShadow(color: AppColors.shadowColor, blurRadius: 8, offset: Offset(0, 2)),
  ];

  /// Elevated component — dialog, bottom sheet, dropdown
  static const elevated = [
    BoxShadow(color: Color(0x1A2D50E0), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A0F1B4D), blurRadius: 4,  offset: Offset(0, 1)),
  ];

  /// Button active press effect
  static const buttonPressed = [
    BoxShadow(color: Color(0x402D50E0), blurRadius: 12, offset: Offset(0, 4)),
  ];
}

// -----------------------------------------------------------------------------
// STATUS BADGE HELPERS
// Centralises status → color mapping so it never diverges across screens.
// -----------------------------------------------------------------------------
enum EventStatus { pending, approved, rejected, active, draft }

extension EventStatusStyle on EventStatus {
  String get label {
    switch (this) {
      case EventStatus.pending:  return 'Pending';
      case EventStatus.approved: return 'Approved';
      case EventStatus.rejected: return 'Rejected';
      case EventStatus.active:   return 'Active';
      case EventStatus.draft:    return 'Draft';
    }
  }

  Color get backgroundColor {
    switch (this) {
      case EventStatus.pending:  return AppColors.warningTint;
      case EventStatus.approved: return AppColors.successTint;
      case EventStatus.rejected: return AppColors.errorTint;
      case EventStatus.active:   return AppColors.primaryTint;
      case EventStatus.draft:    return const Color(0xFFF5F6FA);
    }
  }

  Color get textColor {
    switch (this) {
      case EventStatus.pending:  return AppColors.warningText;
      case EventStatus.approved: return AppColors.successText;
      case EventStatus.rejected: return AppColors.errorText;
      case EventStatus.active:   return AppColors.primaryDark;
      case EventStatus.draft:    return AppColors.textMuted;
    }
  }

  Color get borderColor {
    switch (this) {
      case EventStatus.pending:  return const Color(0xFFFDE4A5);
      case EventStatus.approved: return const Color(0xFFA3E6CC);
      case EventStatus.rejected: return const Color(0xFFFFCCCC);
      case EventStatus.active:   return const Color(0xFFC5D0F5);
      case EventStatus.draft:    return AppColors.borderDefault;
    }
  }
}

// -----------------------------------------------------------------------------
// MATERIAL THEMEDATA
// Drop this directly into MaterialApp.theme
// -----------------------------------------------------------------------------
abstract class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',

      // ── Color scheme ───────────────────────────────────────────────────
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary:   AppColors.primaryMain,
        onPrimary: AppColors.textOnPrimary,
        primaryContainer: AppColors.primaryTint,
        onPrimaryContainer: AppColors.primaryDark,
        secondary: AppColors.primaryLight,
        onSecondary: AppColors.textOnPrimary,
        secondaryContainer: AppColors.primaryTint,
        onSecondaryContainer: AppColors.primaryDark,
        tertiary: AppColors.successMain,
        onTertiary: AppColors.textOnPrimary,
        tertiaryContainer: AppColors.successTint,
        onTertiaryContainer: AppColors.successText,
        error: AppColors.errorMain,
        onError: AppColors.textOnPrimary,
        errorContainer: AppColors.errorTint,
        onErrorContainer: AppColors.errorText,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.textBody,
        onSurfaceVariant: AppColors.textMuted,
        outline: AppColors.borderDefault,
        outlineVariant: AppColors.borderDefault,
        scrim: Color(0x800F1B4D),
        shadow: AppColors.primaryDeep,
        surfaceTint: AppColors.primaryTint,
        inverseSurface: AppColors.primaryDeep,
        onInverseSurface: AppColors.textOnDark,
        inversePrimary: AppColors.primaryLight,
      ),

      scaffoldBackgroundColor: AppColors.surfacePage,

      // ── AppBar ─────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surfaceCard,
        foregroundColor: AppColors.textHeading,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        scrolledUnderElevation: 1,
        titleTextStyle: AppTextStyles.h3,
        iconTheme: const IconThemeData(color: AppColors.textHeading, size: 22),
        actionsIconTheme: const IconThemeData(color: AppColors.textMuted, size: 22),
        shape: const Border(
          bottom: BorderSide(color: AppColors.borderDefault, width: 0.5),
        ),
      ),

      // ── Bottom Navigation ──────────────────────────────────────────────
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.surfaceCard,
        selectedItemColor: AppColors.primaryMain,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),

      // ── NavigationBar (M3) ─────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surfaceCard,
        indicatorColor: AppColors.primaryTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.primaryMain, size: 22);
          }
          return const IconThemeData(color: AppColors.textMuted, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTextStyles.labelSmall.copyWith(color: AppColors.primaryMain);
          }
          return AppTextStyles.labelSmall;
        }),
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      // ── Drawer (Admin Sidebar) ─────────────────────────────────────────
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.surfaceSidebar,
        elevation: 0,
        width: 220,
      ),

      // ── Cards ──────────────────────────────────────────────────────────
      cardTheme: const CardThemeData(
        elevation: 0,
      ),

      // ── Elevated Button ────────────────────────────────────────────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryMain,
          foregroundColor: AppColors.textOnPrimary,
          disabledBackgroundColor: AppColors.borderDefault,
          disabledForegroundColor: AppColors.textMuted,
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
          minimumSize: const Size(0, 48),
        ),
      ),

      // ── Outlined Button ───────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryMain,
          side: const BorderSide(color: AppColors.primaryMain, width: 1.5),
          textStyle: AppTextStyles.button.copyWith(color: AppColors.primaryMain),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
          minimumSize: const Size(0, 48),
        ),
      ),

      // ── Text Button ────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryMain,
          textStyle: AppTextStyles.button.copyWith(color: AppColors.primaryMain),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
        ),
      ),

      // ── FilledButton ───────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryMain,
          foregroundColor: AppColors.textOnPrimary,
          textStyle: AppTextStyles.button,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),

      // ── Input / TextField ─────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceCard,
        hintStyle: AppTextStyles.body.copyWith(color: AppColors.textMuted),
        labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.textMuted),
        floatingLabelStyle: AppTextStyles.labelSmall.copyWith(color: AppColors.primaryMain),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: AppRadius.mdBorderRadius,
          borderSide: const BorderSide(color: AppColors.borderDefault, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorderRadius,
          borderSide: const BorderSide(color: AppColors.borderDefault, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorderRadius,
          borderSide: const BorderSide(color: AppColors.primaryMain, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorderRadius,
          borderSide: const BorderSide(color: AppColors.errorMain, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdBorderRadius,
          borderSide: const BorderSide(color: AppColors.errorMain, width: 1.5),
        ),
        prefixIconColor: WidgetStateColor.resolveWith((states) =>
          states.contains(WidgetState.focused) ? AppColors.primaryMain : AppColors.textMuted),
        suffixIconColor: AppColors.textMuted,
      ),

      // ── Chip ──────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.primaryTint,
        selectedColor: AppColors.primaryMain,
        labelStyle: AppTextStyles.labelSmall.copyWith(color: AppColors.primaryDark),
        secondaryLabelStyle: AppTextStyles.labelSmall.copyWith(color: AppColors.textOnPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: const BorderSide(color: AppColors.borderDefault, width: 0.5),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillBorderRadius),
        elevation: 0,
        pressElevation: 0,
      ),

      // ── Divider ────────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 0.5,
        space: 0,
      ),

      // ── List Tile ─────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        tileColor: Colors.transparent,
        selectedTileColor: AppColors.primaryTint,
        selectedColor: AppColors.primaryMain,
        iconColor: AppColors.textMuted,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
        titleTextStyle: AppTextStyles.body,
        subtitleTextStyle: AppTextStyles.caption,
      ),

      // ── Dialog ────────────────────────────────────────────────────────
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surfaceCard,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),

      // ── Bottom Sheet ──────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surfaceCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: AppRadius.xl),
        ),
        showDragHandle: true,
        dragHandleColor: AppColors.borderDefault,
      ),

      // ── Snack Bar ─────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.primaryDeep,
        contentTextStyle: AppTextStyles.body.copyWith(color: AppColors.textOnDark),
        actionTextColor: AppColors.primaryLight,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdBorderRadius),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── Tab Bar ───────────────────────────────────────────────────────
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primaryMain,
        unselectedLabelColor: AppColors.textMuted,
        labelStyle: AppTextStyles.labelLarge,
        unselectedLabelStyle:
            AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted),
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(
            color: AppColors.primaryMain,
            width: 2,
          ),
        ),
      ),

      // ── Switch ────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.textOnPrimary;
          return AppColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryMain;
          return AppColors.borderDefault;
        }),
      ),

      // ── Checkbox ──────────────────────────────────────────────────────
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primaryMain;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.textOnPrimary),
        side: const BorderSide(color: AppColors.borderDefault, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smBorderRadius),
      ),

      // ── Progress Indicator ────────────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primaryMain,
        linearTrackColor: AppColors.primaryTint,
        circularTrackColor: AppColors.primaryTint,
        linearMinHeight: 4,
      ),

      // ── Slider ────────────────────────────────────────────────────────
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.primaryMain,
        inactiveTrackColor: AppColors.primaryTint,
        thumbColor: AppColors.primaryMain,
        overlayColor: Color(0x202D50E0),
        trackHeight: 4,
      ),

      // ── Float Action Button ───────────────────────────────────────────
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.primaryMain,
        foregroundColor: AppColors.textOnPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.pillBorderRadius),
      ),

      // ── Icon ──────────────────────────────────────────────────────────
      iconTheme: const IconThemeData(color: AppColors.textMuted, size: 20),
      primaryIconTheme: const IconThemeData(color: AppColors.primaryMain, size: 20),

      // ── Typography ────────────────────────────────────────────────────
      textTheme: TextTheme(
        displayLarge:  AppTextStyles.h1.copyWith(fontSize: 32),
        displayMedium: AppTextStyles.h1,
        displaySmall:  AppTextStyles.h2,
        headlineLarge: AppTextStyles.h2,
        headlineMedium: AppTextStyles.h3,
        headlineSmall:  AppTextStyles.h4,
        titleLarge:   AppTextStyles.h3,
        titleMedium:  AppTextStyles.h4,
        titleSmall:   AppTextStyles.labelLarge,
        bodyLarge:    AppTextStyles.bodyLarge,
        bodyMedium:   AppTextStyles.body,
        bodySmall:    AppTextStyles.bodySmall,
        labelLarge:   AppTextStyles.labelLarge,
        labelMedium:  AppTextStyles.label,
        labelSmall:   AppTextStyles.labelSmall,
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// REUSABLE DECORATION HELPERS
// Call these instead of duplicating BoxDecoration across screens.
// -----------------------------------------------------------------------------
abstract class AppDecorations {
  /// Standard white card with border and shadow
  static BoxDecoration card({
    BorderRadius? borderRadius,
    Color? color,
  }) =>
      BoxDecoration(
        color: color ?? AppColors.surfaceCard,
        borderRadius: borderRadius ?? AppRadius.lgBorderRadius,
        border: Border.all(color: AppColors.borderDefault, width: 0.5),
        boxShadow: AppShadows.card,
      );

  /// Admin sidebar background
  static const BoxDecoration sidebar = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.primaryDeep, Color(0xFF0B153A)],
    ),
  );

  /// Hero banner for visitor home page
  static const BoxDecoration heroBanner = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.primaryDeep, AppColors.primaryDark],
    ),
  );

  /// Visitor home event card (dark blue)
  static BoxDecoration eventCardDark = BoxDecoration(
    borderRadius: AppRadius.lgBorderRadius,
    gradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.primaryDark, AppColors.primaryDeep],
    ),
    boxShadow: AppShadows.elevated,
  );

  /// Status badge container
  static BoxDecoration statusBadge(EventStatus status) => BoxDecoration(
    color: status.backgroundColor,
    borderRadius: AppRadius.pillBorderRadius,
    border: Border.all(color: status.borderColor, width: 0.5),
  );

  /// Primary button gradient (for large CTA buttons)
  static const BoxDecoration primaryButton = BoxDecoration(
    gradient: LinearGradient(
      colors: [AppColors.primaryMain, AppColors.primaryDark],
    ),
    borderRadius: AppRadius.mdBorderRadius,
  );

  /// Input field
  static BoxDecoration inputField({bool focused = false, bool error = false}) =>
      BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.mdBorderRadius,
        border: Border.all(
          color: error
              ? AppColors.errorMain
              : focused
                  ? AppColors.primaryMain
                  : AppColors.borderDefault,
          width: focused || error ? 1.5 : 1,
        ),
      );
}

// -----------------------------------------------------------------------------
// GENRE BADGE WIDGET HELPER
// Usage: GenreBadgeStyle.forGenre('Rock')
// -----------------------------------------------------------------------------
abstract class GenreBadgeStyle {
  static ({Color bg, Color text}) forGenre(String genre) {
    switch (genre.toLowerCase()) {
      case 'rock':     return (bg: AppColors.genreRock.bg,     text: AppColors.genreRock.text);
      case 'jazz':     return (bg: AppColors.genreJazz.bg,     text: AppColors.genreJazz.text);
      case 'indie':    return (bg: AppColors.genreIndie.bg,    text: AppColors.genreIndie.text);
      case 'dj':
      case 'dj/edm':
      case 'edm':      return (bg: AppColors.genreDJ.bg,       text: AppColors.genreDJ.text);
      case 'pop':
      case 'k-pop':    return (bg: AppColors.genrePop.bg,      text: AppColors.genrePop.text);
      case 'festival': return (bg: AppColors.genreFestival.bg, text: AppColors.genreFestival.text);
      case 'showcase': return (bg: AppColors.genreShowcase.bg, text: AppColors.genreShowcase.text);
      default:         return (bg: AppColors.primaryTint,      text: AppColors.primaryDark);
    }
  }
}