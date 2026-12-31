import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../core/sync_activity.dart';
import '../l10n/language.dart';

part 'entry_sheet.dart';

const String kAppVersion = 'v1.0.0';
const String kFontBody = 'Inter';
const String kFontHeading = 'PlusJakartaSans';

// Fresh Emerald & Crisp Slate ("Modern Tindahan") — Light Mode defaults.
const teal = Color(0xff059669); // Emerald 600 (Primary Brand)
const emeraldStrong = Color(0xff047857); // Emerald 700 (Hover / Small AA text)
const mint = Color(0xffecfdf5); // Emerald 50 (Primary Soft Tint)
const gold = Color(0xfffef3c7); // Warm Amber Soft (Badge / Utang Tint)
const ink = Color(0xff0f172a); // Ink Slate (Primary Text)
const slateMuted = Color(0xff475569); // Cool Gray (Secondary Text)
const slateBorder = Color(0xffe2e8f0); // Soft Gray (Border / Divider)
const error = Color(0xffb91c1c); // Danger Red
const errorTint = Color(0xfffee2e2); // Danger Soft BG
const warning = Color(0xff92400e); // Warning / Utang Amber (AA+ on warm tint)
const info = Color(0xff0369a1); // Sky Info
const infoTint = Color(0xffe0f2fe); // Sky Info Soft BG

/// Accessible category swatch palettes shared by category badges and product
/// avatars across Light and Dark themes.
({Color bg, Color fg, Color swatch}) sariCategoryPalette(
  String colorKey, {
  required bool dark,
}) => switch (colorKey) {
  'emerald' => (
    bg: dark ? const Color(0x66065f46) : const Color(0xffd1fae5),
    fg: dark ? const Color(0xff6ee7b7) : const Color(0xff065f46),
    swatch: const Color(0xff10b981),
  ),
  'sky' => (
    bg: dark ? const Color(0x66075985) : const Color(0xffe0f2fe),
    fg: dark ? const Color(0xff7dd3fc) : const Color(0xff0369a1),
    swatch: const Color(0xff0ea5e9),
  ),
  'amber' => (
    bg: dark ? const Color(0x6692400e) : const Color(0xfffef3c7),
    fg: dark ? const Color(0xfffcd34d) : const Color(0xff92400e),
    swatch: const Color(0xfff59e0b),
  ),
  'orange' => (
    bg: dark ? const Color(0x669a3412) : const Color(0xffffedd5),
    fg: dark ? const Color(0xfffdba74) : const Color(0xff9a3412),
    swatch: const Color(0xfff97316),
  ),
  'rose' => (
    bg: dark ? const Color(0x669f1239) : const Color(0xffffe4e6),
    fg: dark ? const Color(0xfffda4af) : const Color(0xff9f1239),
    swatch: const Color(0xfff43f5e),
  ),
  'violet' => (
    bg: dark ? const Color(0x665b21b6) : const Color(0xffede9fe),
    fg: dark ? const Color(0xffc4b5fd) : const Color(0xff5b21b6),
    swatch: const Color(0xff8b5cf6),
  ),
  'teal' => (
    bg: dark ? const Color(0x66115e59) : const Color(0xffccfbf1),
    fg: dark ? const Color(0xff5eead4) : const Color(0xff115e59),
    swatch: const Color(0xff14b8a6),
  ),
  _ => (
    bg: dark ? const Color(0x66334155) : const Color(0xfff1f5f9),
    fg: dark ? const Color(0xffcbd5e1) : const Color(0xff334155),
    swatch: const Color(0xff64748b),
  ),
};

/// Accessible Maya e-wallet accent for payment-mix charts.
Color sariMayaColor({required bool dark}) =>
    dark ? const Color(0xffa78bfa) : const Color(0xff7c3aed);

const double kRadiusCard = 16;
const double kRadiusControl = 12;
const double kRadiusInner = 10;

const corners = BorderRadius.all(Radius.circular(kRadiusCard));
const controlCorners = BorderRadius.all(Radius.circular(kRadiusControl));
const innerCorners = BorderRadius.all(Radius.circular(kRadiusInner));
const gap = SizedBox(height: 8, width: 8);
const strong = TextStyle(
  fontFamily: kFontHeading,
  fontSize: 18,
  fontWeight: FontWeight.bold,
);
const amount = TextStyle(
  fontFamily: kFontHeading,
  fontSize: 24,
  fontWeight: FontWeight.w800,
  fontFeatures: [FontFeature.tabularFigures()],
);

@immutable
class SariColors extends ThemeExtension<SariColors> {
  const SariColors({
    required this.background,
    required this.surface,
    required this.elevatedSurface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryStrong,
    required this.onPrimary,
    required this.primarySoft,
    required this.heroBg,
    required this.onHero,
    required this.heroSecondary,
    required this.heroChipBg,
    required this.accent,
    required this.accentSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.infoSoft,
    required this.badgeBg,
    required this.badgeFg,
  });

  final Color background;
  final Color surface;
  final Color elevatedSurface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryStrong;
  final Color onPrimary;
  final Color primarySoft;
  final Color heroBg;
  final Color onHero;
  final Color heroSecondary;
  final Color heroChipBg;
  final Color accent;
  final Color accentSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;
  final Color infoSoft;
  final Color badgeBg;
  final Color badgeFg;

  static const light = SariColors(
    background: Color(0xfff8fafc),
    surface: Color(0xffffffff),
    elevatedSurface: Color(0xfff1f5f9),
    border: Color(0xffe2e8f0),
    textPrimary: Color(0xff0f172a),
    textSecondary: Color(0xff475569),
    textMuted: Color(0xff64748b),
    primary: emeraldStrong,
    primaryStrong: Color(0xff047857),
    onPrimary: Color(0xffffffff),
    primarySoft: Color(0xffecfdf5),
    heroBg: emeraldStrong,
    onHero: Color(0xffffffff),
    heroSecondary: Color(0xffecfdf5),
    heroChipBg: Color(0xff064e3b),
    accent: Color(0xff0ea5e9),
    accentSoft: Color(0xffe0f2fe),
    success: Color(0xff15803d),
    successSoft: Color(0xffdcfce7),
    warning: Color(0xff92400e),
    warningSoft: Color(0xfffef3c7),
    danger: Color(0xffb91c1c),
    dangerSoft: Color(0xfffee2e2),
    info: Color(0xff0369a1),
    infoSoft: Color(0xffe0f2fe),
    badgeBg: Color(0xfffde68a),
    badgeFg: Color(0xff0f172a),
  );

  static const dark = SariColors(
    background: Color(0xff0f172a),
    surface: Color(0xff1e293b),
    elevatedSurface: Color(0xff273549),
    border: Color(0xff334155),
    textPrimary: Color(0xfff8fafc),
    textSecondary: Color(0xffcbd5e1),
    textMuted: Color(0xff94a3b8),
    primary: Color(0xff10b981),
    primaryStrong: Color(0xff34d399),
    onPrimary: Color(0xff022c22),
    primarySoft: Color(0xff0b3329),
    heroBg: Color(0xff065f46),
    onHero: Color(0xfff8fafc),
    heroSecondary: Color(0xffd1fae5),
    heroChipBg: Color(0xff022c22),
    accent: Color(0xff38bdf8),
    accentSoft: Color(0xff0d2f49),
    success: Color(0xff4ade80),
    successSoft: Color(0xff123623),
    warning: Color(0xfffbbf24),
    warningSoft: Color(0xff3f240d),
    danger: Color(0xfff87171),
    dangerSoft: Color(0xff42181c),
    info: Color(0xff38bdf8),
    infoSoft: Color(0xff0d2f49),
    badgeBg: Color(0xff3f240d),
    badgeFg: Color(0xfffbbf24),
  );

  @override
  SariColors copyWith({
    Color? background,
    Color? surface,
    Color? elevatedSurface,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryStrong,
    Color? onPrimary,
    Color? primarySoft,
    Color? heroBg,
    Color? onHero,
    Color? heroSecondary,
    Color? heroChipBg,
    Color? accent,
    Color? accentSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? danger,
    Color? dangerSoft,
    Color? info,
    Color? infoSoft,
    Color? badgeBg,
    Color? badgeFg,
  }) => SariColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    elevatedSurface: elevatedSurface ?? this.elevatedSurface,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    primary: primary ?? this.primary,
    primaryStrong: primaryStrong ?? this.primaryStrong,
    onPrimary: onPrimary ?? this.onPrimary,
    primarySoft: primarySoft ?? this.primarySoft,
    heroBg: heroBg ?? this.heroBg,
    onHero: onHero ?? this.onHero,
    heroSecondary: heroSecondary ?? this.heroSecondary,
    heroChipBg: heroChipBg ?? this.heroChipBg,
    accent: accent ?? this.accent,
    accentSoft: accentSoft ?? this.accentSoft,
    success: success ?? this.success,
    successSoft: successSoft ?? this.successSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    danger: danger ?? this.danger,
    dangerSoft: dangerSoft ?? this.dangerSoft,
    info: info ?? this.info,
    infoSoft: infoSoft ?? this.infoSoft,
    badgeBg: badgeBg ?? this.badgeBg,
    badgeFg: badgeFg ?? this.badgeFg,
  );

  @override
  SariColors lerp(ThemeExtension<SariColors>? other, double t) {
    if (other is! SariColors) return this;
    return SariColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      heroBg: Color.lerp(heroBg, other.heroBg, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      heroSecondary: Color.lerp(heroSecondary, other.heroSecondary, t)!,
      heroChipBg: Color.lerp(heroChipBg, other.heroChipBg, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSoft: Color.lerp(dangerSoft, other.dangerSoft, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoSoft: Color.lerp(infoSoft, other.infoSoft, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeFg: Color.lerp(badgeFg, other.badgeFg, t)!,
    );
  }
}

extension SariColorsX on BuildContext {
  SariColors get colors =>
      Theme.of(this).extension<SariColors>() ?? SariColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Material 3 Medium/Expanded & iPad regular-width breakpoint (>= 600dp).
  static const double wideBreakpoint = 600;

  List<BoxShadow> get cardShadow => isDarkMode
      ? const []
      : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ];

  TextStyle get displayStyle => TextStyle(
    fontFamily: kFontHeading,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: colors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get titleStyle => TextStyle(
    fontFamily: kFontHeading,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: colors.textPrimary,
  );

  TextStyle get strongStyle => TextStyle(
    fontFamily: kFontHeading,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: colors.textPrimary,
  );

  TextStyle get amountStyle => TextStyle(
    fontFamily: kFontHeading,
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: colors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get kpiAmountStyle => TextStyle(
    fontFamily: kFontHeading,
    fontSize: 20,
    fontWeight: FontWeight.w800,
    color: colors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  TextStyle get labelStyle => TextStyle(
    fontFamily: kFontBody,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: colors.textSecondary,
  );

  TextStyle get captionStyle => TextStyle(
    fontFamily: kFontBody,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: colors.textSecondary,
  );
}

/// Compact confirm button style for AlertDialog actions so dialogs stay
/// balanced on narrow 360px phones while preserving 48dp touch height.
ButtonStyle dialogConfirmButtonStyle(BuildContext context) {
  final c = context.colors;
  return FilledButton.styleFrom(
    backgroundColor: c.primary,
    foregroundColor: c.onPrimary,
    minimumSize: const Size(64, 48),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    textStyle: const TextStyle(
      fontFamily: kFontHeading,
      fontSize: 14.5,
      fontWeight: FontWeight.w700,
    ),
    shape: const RoundedRectangleBorder(borderRadius: controlCorners),
  );
}

/// Destructive confirm button style for AlertDialog actions with proper
/// disabled-state contrast and dark-mode `onError` foreground.
ButtonStyle dialogDangerButtonStyle(BuildContext context) {
  final c = context.colors;
  final scheme = Theme.of(context).colorScheme;
  return ButtonStyle(
    backgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return c.danger.withValues(alpha: 0.32);
      }
      return c.danger;
    }),
    foregroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return c.textMuted;
      }
      return scheme.onError;
    }),
    minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    ),
    textStyle: const WidgetStatePropertyAll(
      TextStyle(
        fontFamily: kFontHeading,
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
      ),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: controlCorners),
    ),
  );
}

class AppThemeMode extends InheritedWidget {
  const AppThemeMode({
    super.key,
    required this.darkMode,
    required this.toggle,
    required super.child,
  });

  final bool darkMode;
  final VoidCallback toggle;

  static AppThemeMode? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppThemeMode>();

  @override
  bool updateShouldNotify(AppThemeMode oldWidget) =>
      oldWidget.darkMode != darkMode;
}

ThemeData _buildTheme(Brightness brightness, SariColors c) {
  final isDark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        onPrimary: c.onPrimary,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.textPrimary,
        secondary: c.accent,
        onSecondary: isDark ? const Color(0xff082f49) : Colors.white,
        secondaryContainer: c.accentSoft,
        onSecondaryContainer: c.textPrimary,
        surface: c.surface,
        onSurface: c.textPrimary,
        onSurfaceVariant: c.textSecondary,
        outline: c.border,
        outlineVariant: c.border,
        error: c.danger,
        onError: isDark ? const Color(0xff450a0a) : Colors.white,
        errorContainer: c.dangerSoft,
        onErrorContainer: c.danger,
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: kFontBody,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    cardColor: c.surface,
    dividerColor: c.border,
    extensions: [c],
    textTheme: TextTheme(
      displaySmall: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: c.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: kFontBody,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: c.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: kFontBody,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: c.textPrimary,
      ),
      labelLarge: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
      labelSmall: TextStyle(
        fontFamily: kFontBody,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: c.textSecondary,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: corners),
      titleTextStyle: TextStyle(
        fontFamily: kFontHeading,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: c.textPrimary,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? c.elevatedSurface : const Color(0xff0f172a),
      contentTextStyle: const TextStyle(
        fontFamily: kFontBody,
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xfff8fafc),
      ),
      shape: const RoundedRectangleBorder(borderRadius: controlCorners),
      elevation: 4,
    ),
    dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: TextStyle(color: c.textMuted),
      labelStyle: TextStyle(color: c.textSecondary),
      border: OutlineInputBorder(
        borderRadius: controlCorners,
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: controlCorners,
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: controlCorners,
        borderSide: BorderSide(color: c.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: controlCorners,
        borderSide: BorderSide(color: c.danger, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: controlCorners,
        borderSide: BorderSide(color: c.danger, width: 1.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(
          fontFamily: kFontHeading,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(borderRadius: controlCorners),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primaryStrong,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: c.border),
        textStyle: const TextStyle(
          fontFamily: kFontHeading,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedRectangleBorder(borderRadius: controlCorners),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.primaryStrong,
        minimumSize: const Size(48, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
        textStyle: const TextStyle(
          fontFamily: kFontBody,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.primarySoft,
      side: BorderSide(color: c.border),
      labelStyle: TextStyle(color: c.textPrimary, fontFamily: kFontBody),
    ),
  );
}

final lightTheme = _buildTheme(Brightness.light, SariColors.light);
final darkTheme = _buildTheme(Brightness.dark, SariColors.dark);
final theme = lightTheme;

enum AppTab { dashboard, products, customers, more, settings }

class GlobalNavActions {
  const GlobalNavActions({
    required this.onDashboard,
    required this.onProducts,
    required this.onNewSale,
    required this.onCustomers,
    required this.onMore,
    this.productsAvailable = true,
    this.customersAvailable = true,
  });

  final void Function(BuildContext context) onDashboard;
  final void Function(BuildContext context) onProducts;
  final void Function(BuildContext context) onNewSale;
  final void Function(BuildContext context) onCustomers;
  final void Function(BuildContext context) onMore;
  final bool productsAvailable;
  final bool customersAvailable;
}

class GlobalNavController extends ValueNotifier<GlobalNavActions?> {
  GlobalNavController() : super(null);
  bool _disposed = false;
  GlobalNavActions? _actions;

  @override
  GlobalNavActions? get value => _actions;

  void bindImmediate(GlobalNavActions actions) {
    if (_disposed) return;
    _actions = actions;
  }

  void setActions(GlobalNavActions? actions) {
    if (_disposed || _actions == actions) return;
    _actions = actions;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class GlobalNavScope extends InheritedNotifier<GlobalNavController> {
  const GlobalNavScope({
    super.key,
    required GlobalNavController controller,
    required super.child,
  }) : super(notifier: controller);

  static GlobalNavController? controllerOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlobalNavScope>()?.notifier;

  static GlobalNavActions? actionsOf(BuildContext context) =>
      controllerOf(context)?.value;
}

class DemoPage extends StatelessWidget {
  const DemoPage({
    super.key,
    required this.child,
    this.title,
    this.header,
    this.back,
    this.drawer,
    this.trailing,
    this.activeTab,
    this.showBottomNav = true,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
    this.maxContentWidth,
  });
  final Widget child;
  final String? title;
  final Widget? header;
  final VoidCallback? back;
  final Widget? drawer;
  final Widget? trailing;
  final AppTab? activeTab;
  final bool showBottomNav;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  final double? maxContentWidth;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final globalNav = showBottomNav ? GlobalNavScope.actionsOf(context) : null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.background,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= SariColorsX.wideBreakpoint;
          final useNavRail =
              isWide && bottomNavigationBar == null && globalNav != null;
          final effectiveBottomBar =
              bottomNavigationBar ??
              (!useNavRail && globalNav != null
                  ? _GlobalBottomBar(activeTab: activeTab, actions: globalNav)
                  : null);
          return Scaffold(
            drawer: drawer,
            floatingActionButton: floatingActionButton,
            floatingActionButtonLocation: floatingActionButtonLocation,
            bottomNavigationBar: effectiveBottomBar,
            body: Builder(
              builder: (scaffoldContext) {
                final content = SafeArea(
                  left: !useNavRail,
                  bottom: effectiveBottomBar == null,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: isWide ? (maxContentWidth ?? 1040) : 480,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          isWide ? 24 : 16,
                          0,
                          isWide ? 24 : 16,
                          effectiveBottomBar == null ? 8 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (drawer != null ||
                                back != null ||
                                title != null ||
                                header != null ||
                                trailing != null)
                              SizedBox(
                                height:
                                    ((header == null
                                                ? 48
                                                : constraints.maxHeight < 700
                                                ? 54
                                                : 64) *
                                            MediaQuery.textScalerOf(context)
                                                .scale(1.0)
                                                .clamp(1.0, 1.5))
                                        .roundToDouble(),
                                child: ValueListenableBuilder<int>(
                                  valueListenable: SyncActivity.instance,
                                  builder: (context, activeSyncs, _) {
                                    final syncing = activeSyncs > 0;
                                    final Widget? leadingWidget = drawer != null
                                        ? IconButton(
                                            key: const ValueKey('menu-button'),
                                            onPressed: () =>
                                                Scaffold.of(scaffoldContext)
                                                    .openDrawer(),
                                            tooltip: t('Menu', 'Menu'),
                                            icon: Icon(
                                              Icons.menu,
                                              color: c.textPrimary,
                                            ),
                                          )
                                        : back != null
                                        ? IconButton(
                                            onPressed: back,
                                            tooltip: t('Back', 'Bumalik'),
                                            icon: Icon(
                                              Icons.arrow_back,
                                              color: c.textPrimary,
                                            ),
                                          )
                                        : null;
                                    final Widget? trailingWidget =
                                        (!syncing && trailing == null)
                                        ? null
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (syncing)
                                                Padding(
                                                  key: const ValueKey(
                                                    'sync-active-indicator',
                                                  ),
                                                  padding: EdgeInsets.only(
                                                    right: trailing != null
                                                        ? 2
                                                        : 8,
                                                  ),
                                                  child: _SpinningSyncIcon(
                                                    color: c.primary,
                                                    tooltip: t(
                                                      'Syncing...',
                                                      'Nagsi-sync...',
                                                    ),
                                                  ),
                                                ),
                                              ?trailing,
                                            ],
                                          );
                                    return NavigationToolbar(
                                      centerMiddle: header == null,
                                      middleSpacing: 8,
                                      leading: leadingWidget,
                                      middle:
                                          header ??
                                          (title == null
                                              ? null
                                              : Text(
                                                  title!,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                  style: context.strongStyle
                                                      .copyWith(fontSize: 20),
                                                )),
                                      trailing: trailingWidget,
                                    );
                                  },
                                ),
                              ),
                            Expanded(child: child),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                if (!useNavRail) return content;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _GlobalNavRail(activeTab: activeTab, actions: globalNav),
                    VerticalDivider(width: 1, thickness: 1, color: c.border),
                    Expanded(child: content),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class MoneyText extends StatelessWidget {
  const MoneyText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(text, style: style ?? context.amountStyle),
  );
}

class _GlobalBottomBar extends StatelessWidget {
  const _GlobalBottomBar({required this.activeTab, required this.actions});

  final AppTab? activeTab;
  final GlobalNavActions actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Language.of(context);
    return BottomAppBar(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      height:
          68 + (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(0, 24),
      padding: EdgeInsets.zero,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Row(
            children: [
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-dashboard'),
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: t('Home', 'Home'),
                  tooltip: t('Dashboard', 'Dashboard'),
                  active: activeTab == AppTab.dashboard,
                  pillHighlight: true,
                  onTap: () => actions.onDashboard(context),
                ),
              ),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-products'),
                  icon: Icons.inventory_2_outlined,
                  activeIcon: Icons.inventory_2_rounded,
                  label: t('Products', 'Paninda'),
                  tooltip: actions.productsAvailable
                      ? t('Products', 'Paninda')
                      : t('Products (Preview)', 'Paninda (Preview)'),
                  active: activeTab == AppTab.products,
                  pillHighlight: true,
                  muted: !actions.productsAvailable,
                  onTap: activeTab == AppTab.products
                      ? null
                      : () => actions.onProducts(context),
                ),
              ),
              const SizedBox(width: 2),
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 360 ? 70 : 78,
                height: 48,
                child: FilledButton(
                  key: const ValueKey('fab-new-sale'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    minimumSize: Size.zero,
                    shape: const RoundedRectangleBorder(borderRadius: corners),
                  ),
                  onPressed: () => actions.onNewSale(context),
                  child: Tooltip(
                    message: t.newSale,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add, size: 21),
                          const SizedBox(width: 3),
                          Text(
                            t('Sell', 'Benta'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-customers'),
                  icon: Icons.people_outline,
                  activeIcon: Icons.people_rounded,
                  label: t('Suki', 'Suki'),
                  tooltip: actions.customersAvailable
                      ? t('Customers', 'Mga Suki')
                      : t('Customers (Preview)', 'Mga Suki (Preview)'),
                  active: activeTab == AppTab.customers,
                  pillHighlight: true,
                  muted: !actions.customersAvailable,
                  onTap: activeTab == AppTab.customers
                      ? null
                      : () => actions.onCustomers(context),
                ),
              ),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-more'),
                  icon: Icons.more_horiz,
                  activeIcon: Icons.more_horiz_rounded,
                  label: t('More', 'Iba pa'),
                  tooltip: t('More', 'Iba pa'),
                  active:
                      activeTab == AppTab.more || activeTab == AppTab.settings,
                  pillHighlight: true,
                  onTap: activeTab == AppTab.more
                      ? null
                      : () => actions.onMore(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlobalNavRail extends StatelessWidget {
  const _GlobalNavRail({required this.activeTab, required this.actions});

  final AppTab? activeTab;
  final GlobalNavActions actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = Language.of(context);
    return Material(
      key: const ValueKey('global-nav-rail'),
      color: c.surface,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: 84,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 72,
                  height: 48,
                  child: FilledButton(
                    key: const ValueKey('fab-new-sale'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      shape: const RoundedRectangleBorder(
                        borderRadius: corners,
                      ),
                    ),
                    onPressed: () => actions.onNewSale(context),
                    child: Tooltip(
                      message: t.newSale,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.add, size: 20),
                            const SizedBox(width: 2),
                            Text(
                              t('Sell', 'Benta'),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: _GlobalNavShortcut(
                    key: const ValueKey('nav-dashboard'),
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home_rounded,
                    label: t('Home', 'Home'),
                    tooltip: t('Dashboard', 'Dashboard'),
                    active: activeTab == AppTab.dashboard,
                    pillHighlight: true,
                    onTap: () => actions.onDashboard(context),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: _GlobalNavShortcut(
                    key: const ValueKey('nav-products'),
                    icon: Icons.inventory_2_outlined,
                    activeIcon: Icons.inventory_2_rounded,
                    label: t('Products', 'Paninda'),
                    tooltip: actions.productsAvailable
                        ? t('Products', 'Paninda')
                        : t('Products (Preview)', 'Paninda (Preview)'),
                    active: activeTab == AppTab.products,
                    pillHighlight: true,
                    muted: !actions.productsAvailable,
                    onTap: activeTab == AppTab.products
                        ? null
                        : () => actions.onProducts(context),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: _GlobalNavShortcut(
                    key: const ValueKey('nav-customers'),
                    icon: Icons.people_outline,
                    activeIcon: Icons.people_rounded,
                    label: t('Suki', 'Suki'),
                    tooltip: actions.customersAvailable
                        ? t('Customers', 'Mga Suki')
                        : t('Customers (Preview)', 'Mga Suki (Preview)'),
                    active: activeTab == AppTab.customers,
                    pillHighlight: true,
                    muted: !actions.customersAvailable,
                    onTap: activeTab == AppTab.customers
                        ? null
                        : () => actions.onCustomers(context),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: _GlobalNavShortcut(
                    key: const ValueKey('nav-more'),
                    icon: Icons.more_horiz,
                    activeIcon: Icons.more_horiz_rounded,
                    label: t('More', 'Iba pa'),
                    tooltip: t('More', 'Iba pa'),
                    active:
                        activeTab == AppTab.more ||
                        activeTab == AppTab.settings,
                    pillHighlight: true,
                    onTap: activeTab == AppTab.more
                        ? null
                        : () => actions.onMore(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlobalNavShortcut extends StatelessWidget {
  const _GlobalNavShortcut({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.active = false,
    this.pillHighlight = false,
    this.muted = false,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;
  final bool pillHighlight;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = muted
        ? c.textMuted
        : (active ? c.primaryStrong : c.textSecondary);
    return Semantics(
      button: true,
      selected: active,
      enabled: !muted,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: Opacity(
          opacity: muted ? 0.55 : 1.0,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: onTap,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: pillHighlight && active
                    ? BoxDecoration(
                        color: c.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      )
                    : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(active ? activeIcon : icon, color: color, size: 23),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: kFontBody,
                          color: color,
                          fontSize: 12,
                          fontWeight: active
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SpinningSyncIcon extends StatefulWidget {
  const _SpinningSyncIcon({required this.color, required this.tooltip});

  final Color color;
  final String tooltip;

  @override
  State<_SpinningSyncIcon> createState() => _SpinningSyncIconState();
}

class _SpinningSyncIconState extends State<_SpinningSyncIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce != _reduceMotion ||
        (!_reduceMotion && !_controller.isAnimating)) {
      _reduceMotion = reduce;
      if (_reduceMotion) {
        _controller.stop();
        _controller.value = 0;
      } else {
        _controller.repeat();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    child: _reduceMotion
        ? Icon(Icons.sync, color: widget.color, size: 22)
        : RotationTransition(
            turns: _controller,
            child: Icon(Icons.sync, color: widget.color, size: 22),
          ),
  );
}

/// Shared local storefront illustration used on the Dashboard and Login hero cards.
/// Set [watermark] to true on text-bearing hero cards so the illustration uses
/// debossed deeper-emerald tones that never reduce foreground white-text contrast.
class SariStorefrontArtwork extends StatelessWidget {
  const SariStorefrontArtwork({super.key, this.watermark = false});

  final bool watermark;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2.6,
    child: CustomPaint(
      painter: _SariStorefrontPainter(
        context.colors,
        isDark: context.isDarkMode,
        watermark: watermark,
      ),
    ),
  );
}

class _SariStorefrontPainter extends CustomPainter {
  const _SariStorefrontPainter(
    this.colors, {
    required this.isDark,
    required this.watermark,
  });
  final SariColors colors;
  final bool isDark;
  final bool watermark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320);
    final p = Paint();
    void box(double x, double y, double w, double h, Color color) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p..color = color);
    final Color sun;
    final Color leaf;
    final Color wall;
    final Color frame;
    final Color awningAlt;
    if (watermark) {
      // Strictly darker than heroBg so overlaid white text always clears AA.
      sun = isDark ? const Color(0xff022c22) : const Color(0xff064e3b);
      leaf = isDark ? const Color(0xff011c16) : const Color(0xff022c22);
      wall = isDark ? const Color(0xff043927) : const Color(0xff065f46);
      frame = isDark ? const Color(0xff011c16) : const Color(0xff022c22);
      awningAlt = isDark ? const Color(0xff043927) : const Color(0xff065f46);
    } else {
      sun = isDark ? const Color(0xfffcd34d) : const Color(0xfffde68a);
      leaf = isDark ? const Color(0xff059669) : const Color(0xff34d399);
      wall = isDark ? const Color(0xffd1fae5) : const Color(0xffecfdf5);
      frame = isDark ? const Color(0xff022c22) : const Color(0xff0f172a);
      awningAlt = isDark ? const Color(0xffe2e8f0) : Colors.white;
    }
    canvas.drawCircle(const Offset(242, 50), 35, p..color = sun);
    for (final x in [30.0, 290.0]) {
      canvas.drawCircle(Offset(x, 145), 34, p..color = leaf);
      canvas.drawCircle(Offset(x, 158), 20, p..color = wall);
    }
    box(64, 58, 192, 102, wall);
    box(80, 78, 100, 64, frame);
    box(192, 78, 48, 82, frame);
    box(198, 86, 36, 40, colors.heroBg);
    box(74, 138, 112, 8, sun);
    for (var i = 0; i < 6; i++) {
      box(
        87 + i * 15.0,
        110 - i % 3 * 5,
        10,
        28 + i % 3 * 5,
        i.isEven ? sun : wall,
      );
    }
    for (var i = 0; i < 9; i++) {
      final color = i.isEven ? sun : awningAlt;
      final x = 52 + i * 24.0;
      canvas.drawPath(
        Path()
          ..moveTo(x, 53)
          ..lineTo(70 + i * 20, 18)
          ..lineTo(90 + i * 20, 18)
          ..lineTo(x + 24, 53)
          ..close(),
        p..color = color,
      );
      canvas.drawCircle(Offset(x + 12, 53), 12, p);
    }
  }

  @override
  bool shouldRepaint(_SariStorefrontPainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.isDark != isDark ||
      oldDelegate.watermark != watermark;
}

/// Reusable friendly empty state with soft icon halo, title, optional helper,
/// and optional direct CTA button.
class SariEmptyState extends StatelessWidget {
  const SariEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: c.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: c.primaryStrong),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: context.captionStyle.copyWith(fontSize: 13.5),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onAction,
                style: dialogConfirmButtonStyle(context),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Subtle loading placeholder that avoids harsh blank flashes on slower devices.
class SariLoadingView extends StatelessWidget {
  const SariLoadingView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.8,
              color: c.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            Text(message!, style: context.captionStyle),
          ],
        ],
      ),
    );
  }
}

class SariActionTile extends StatelessWidget {
  const SariActionTile({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.iconBg,
    this.compact,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? iconBg;
  final bool? compact;
  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isCompact = compact ?? MediaQuery.sizeOf(context).height < 700;
    return Material(
      color: c.elevatedSurface,
      borderRadius: controlCorners,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: isCompact ? 7 : 10,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: iconBg ?? c.primarySoft,
                  borderRadius: innerCorners,
                ),
                child: Icon(
                  icon,
                  color: iconColor ?? c.primaryStrong,
                  size: 20,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                  color: c.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
