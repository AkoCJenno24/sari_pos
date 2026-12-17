import 'package:material_ui/material_ui.dart';

import '../core/sync_activity.dart';
import '../l10n/language.dart';

const String kAppVersion = 'v1.0.0';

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
const warning = Color(0xffb45309); // Warning / Utang Amber
const info = Color(0xff0369a1); // Sky Info
const infoTint = Color(0xffe0f2fe); // Sky Info Soft BG

const corners = BorderRadius.all(Radius.circular(16));
const gap = SizedBox(height: 8, width: 8);
const strong = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
const amount = TextStyle(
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
    textMuted: Color(0xff94a3b8),
    primary: Color(0xff059669),
    primaryStrong: Color(0xff047857),
    onPrimary: Color(0xffffffff),
    primarySoft: Color(0xffecfdf5),
    accent: Color(0xff0ea5e9),
    accentSoft: Color(0xffe0f2fe),
    success: Color(0xff15803d),
    successSoft: Color(0xffdcfce7),
    warning: Color(0xffb45309),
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
    textSecondary: Color(0xff94a3b8),
    textMuted: Color(0xff64748b),
    primary: Color(0xff10b981),
    primaryStrong: Color(0xff34d399),
    onPrimary: Color(0xff022c22),
    primarySoft: Color(0x73064e3b),
    accent: Color(0xff38bdf8),
    accentSoft: Color(0x800c4a6e),
    success: Color(0xff4ade80),
    successSoft: Color(0x8014532d),
    warning: Color(0xfffbbf24),
    warningSoft: Color(0x8078350f),
    danger: Color(0xfff87171),
    dangerSoft: Color(0x807f1d1d),
    info: Color(0xff38bdf8),
    infoSoft: Color(0x800c4a6e),
    badgeBg: Color(0x8078350f),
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

  TextStyle get strongStyle => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: colors.textPrimary,
  );

  TextStyle get amountStyle => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w800,
    color: colors.textPrimary,
    fontFeatures: const [FontFeature.tabularFigures()],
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
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    cardColor: c.surface,
    dividerColor: c.border,
    extensions: [c],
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
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: DividerThemeData(color: c.border, thickness: 1),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: TextStyle(color: c.textMuted),
      labelStyle: TextStyle(color: c.textSecondary),
      border: OutlineInputBorder(
        borderRadius: corners,
        borderSide: BorderSide(color: c.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: corners,
        borderSide: BorderSide(color: c.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: corners,
        borderSide: BorderSide(color: c.primary, width: 1.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        shape: const RoundedRectangleBorder(borderRadius: corners),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.primaryStrong,
        side: BorderSide(color: c.border),
        shape: const RoundedRectangleBorder(borderRadius: corners),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.primaryStrong),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: c.surface,
      selectedColor: c.primarySoft,
      side: BorderSide(color: c.border),
      labelStyle: TextStyle(color: c.textPrimary),
    ),
  );
}

final lightTheme = _buildTheme(Brightness.light, SariColors.light);
final darkTheme = _buildTheme(Brightness.dark, SariColors.dark);
final theme = lightTheme;

enum AppTab { dashboard, products, customers, settings }

class GlobalNavActions {
  const GlobalNavActions({
    required this.onDashboard,
    required this.onProducts,
    required this.onNewSale,
    required this.onCustomers,
    required this.onSettings,
  });

  final void Function(BuildContext context) onDashboard;
  final void Function(BuildContext context) onProducts;
  final void Function(BuildContext context) onNewSale;
  final void Function(BuildContext context) onCustomers;
  final void Function(BuildContext context) onSettings;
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
    this.back,
    this.drawer,
    this.trailing,
    this.activeTab,
    this.showBottomNav = true,
    this.floatingActionButton,
    this.floatingActionButtonLocation,
    this.bottomNavigationBar,
  });
  final Widget child;
  final String? title;
  final VoidCallback? back;
  final Widget? drawer;
  final Widget? trailing;
  final AppTab? activeTab;
  final bool showBottomNav;
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;
  final Widget? bottomNavigationBar;
  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final globalNav = showBottomNav ? GlobalNavScope.actionsOf(context) : null;
    final effectiveBottomBar =
        bottomNavigationBar ??
        (globalNav != null
            ? _GlobalBottomBar(activeTab: activeTab, actions: globalNav)
            : null);
    final effectiveFab =
        floatingActionButton ??
        (globalNav != null
            ? FloatingActionButton(
                key: const ValueKey('fab-new-sale'),
                tooltip: t.newSale,
                shape: const CircleBorder(),
                elevation: 8,
                backgroundColor: c.primary,
                foregroundColor: c.onPrimary,
                onPressed: () => globalNav.onNewSale(context),
                child: const Icon(Icons.qr_code_scanner_rounded, size: 28),
              )
            : null);
    final effectiveFabLocation =
        floatingActionButtonLocation ??
        (globalNav != null ? FloatingActionButtonLocation.centerDocked : null);
    return Scaffold(
      drawer: drawer,
      floatingActionButton: effectiveFab,
      floatingActionButtonLocation: effectiveFabLocation,
      bottomNavigationBar: effectiveBottomBar,
      body: Builder(
        builder: (scaffoldContext) => SafeArea(
          bottom: effectiveBottomBar == null,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  effectiveBottomBar == null ? 8 : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (drawer != null ||
                        back != null ||
                        title != null ||
                        trailing != null)
                      SizedBox(
                        height: 48,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            if (drawer != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  key: const ValueKey('menu-button'),
                                  onPressed: () =>
                                      Scaffold.of(scaffoldContext).openDrawer(),
                                  tooltip: t('Menu', 'Menu'),
                                  icon: Icon(Icons.menu, color: c.textPrimary),
                                ),
                              )
                            else if (back != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  onPressed: back,
                                  tooltip: t('Back', 'Bumalik'),
                                  icon: Icon(
                                    Icons.arrow_back,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            if (title != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 48,
                                ),
                                child: Text(
                                  title!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: context.strongStyle.copyWith(
                                    fontSize: 20,
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ValueListenableBuilder<int>(
                                valueListenable: SyncActivity.instance,
                                builder: (context, activeSyncs, _) {
                                  final syncing = activeSyncs > 0;
                                  if (!syncing && trailing == null) {
                                    return const SizedBox.shrink();
                                  }
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (syncing)
                                        Padding(
                                          key: const ValueKey(
                                            'sync-active-indicator',
                                          ),
                                          padding: EdgeInsets.only(
                                            right: trailing != null ? 2 : 8,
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
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(child: child),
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
      shape: const CircularNotchedRectangle(),
      notchMargin: 6,
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 10,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      height: 58,
      padding: EdgeInsets.zero,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Row(
            children: [
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-dashboard'),
                  icon: Icons.home_rounded,
                  tooltip: t('Dashboard', 'Dashboard'),
                  active: activeTab == AppTab.dashboard,
                  onTap: () => actions.onDashboard(context),
                ),
              ),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-products'),
                  icon: Icons.inventory_2_outlined,
                  tooltip: t('Products', 'Paninda'),
                  active: activeTab == AppTab.products,
                  onTap: activeTab == AppTab.products
                      ? null
                      : () => actions.onProducts(context),
                ),
              ),
              const SizedBox(width: 72),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-customers'),
                  icon: Icons.people_outline,
                  tooltip: t('Customers', 'Mga Suki'),
                  active: activeTab == AppTab.customers,
                  onTap: activeTab == AppTab.customers
                      ? null
                      : () => actions.onCustomers(context),
                ),
              ),
              Expanded(
                child: _GlobalNavShortcut(
                  key: const ValueKey('nav-settings'),
                  icon: Icons.settings_outlined,
                  tooltip: t('Settings', 'Mga Setting'),
                  active: activeTab == AppTab.settings,
                  onTap: activeTab == AppTab.settings
                      ? null
                      : () => actions.onSettings(context),
                ),
              ),
            ],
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
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = active ? c.primary : c.textSecondary;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 25),
            if (active) ...[
              const SizedBox(height: 3),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: c.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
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
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: widget.tooltip,
    child: RotationTransition(
      turns: _controller,
      child: Icon(Icons.sync, color: widget.color, size: 22),
    ),
  );
}

/// Shared local storefront illustration used on the Dashboard and Login hero cards.
class SariStorefrontArtwork extends StatelessWidget {
  const SariStorefrontArtwork({super.key});

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 2.6,
    child: CustomPaint(painter: _SariStorefrontPainter(context.colors)),
  );
}

class _SariStorefrontPainter extends CustomPainter {
  const _SariStorefrontPainter(this.colors);
  final SariColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320);
    final p = Paint();
    void box(double x, double y, double w, double h, Color color) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), p..color = color);
    const sun = Color(0xfffde68a);
    const leaf = Color(0xff34d399);
    const wall = Color(0xffecfdf5);
    const frame = Color(0xff0f172a);
    canvas.drawCircle(const Offset(242, 50), 35, p..color = sun);
    for (final x in [30.0, 290.0]) {
      canvas.drawCircle(Offset(x, 145), 34, p..color = leaf);
      canvas.drawCircle(Offset(x, 158), 20, p..color = wall);
    }
    box(64, 58, 192, 102, wall);
    box(80, 78, 100, 64, frame);
    box(192, 78, 48, 82, frame);
    box(198, 86, 36, 40, colors.primary);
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
      final color = i.isEven ? sun : Colors.white;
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
      oldDelegate.colors != colors;
}
