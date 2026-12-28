import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/design.dart';
import '../../core/connectivity_native.dart'
    if (dart.library.html) '../../core/connectivity_web.dart';
import '../../core/money.dart';
import '../../core/sync_activity.dart';
import '../../l10n/language.dart';
import '../analytics/presentation/analytics_page.dart';
import '../catalog/application/barcode_scanner.dart';
import '../catalog/application/store_workspace.dart';
import '../catalog/presentation/inventory_page.dart';
import '../catalog/presentation/receive_stock_page.dart';
import '../catalog/presentation/products_page.dart';
import '../checkout/application/checkout.dart';
import '../checkout/presentation/selection.dart';
import '../cloud/application/cloud_gateway.dart';
import '../cloud/domain/backup_and_account.dart';
import '../cloud/domain/plan_entitlements.dart';
import '../cloud/presentation/subscription_plan_page.dart';
import '../customers/presentation/customers_page.dart';
import '../history/presentation/history_page.dart';
import '../money/presentation/cash_drawer_page.dart';
import '../money/presentation/expenses_page.dart';
import '../reports/presentation/reports_page.dart';
import '../security/domain/owner_lock.dart';
import '../security/presentation/owner_lock_page.dart';
import '../settings/presentation/settings_page.dart';
import 'domain/daily_summary.dart';

class Dashboard extends StatefulWidget {
  const Dashboard(
    this.checkout, {
    super.key,
    this.scanner = const OfflineBarcodeScanner(),
    this.biometric = const UnavailableBiometricAuthenticator(),
    this.cloudGateway,
    this.onSignedOut,
    this.connectivityChecker,
  });
  final Checkout checkout;
  final BarcodeScanner scanner;
  final BiometricAuthenticator biometric;
  final CloudGateway? cloudGateway;
  final VoidCallback? onSignedOut;
  final Future<bool> Function()? connectivityChecker;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  Checkout get checkout => widget.checkout;
  late final CloudGateway _gateway =
      widget.cloudGateway ?? const UnavailableCloudGateway();
  StoreWorkspace? get _workspace => checkout.store is StoreWorkspace
      ? checkout.store as StoreWorkspace
      : null;

  late Future<DailySummary>? _summaryFuture = _loadSummary();
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);
  AccountBinding? _account;
  PlanEntitlement? _entitlement;
  int? _productCount;
  int? _inventoryAttentionCount;
  int? _customerCount;
  bool _locked = false;
  bool _isOnline = false;
  bool _autoSyncInFlight = false;
  DateTime? _lastAutoSyncAttempt;
  Timer? _connectivityTimer;
  GlobalNavController? _navController;

  void _startConnectivityTimer() {
    _connectivityTimer?.cancel();
    _connectivityTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkConnectivity(),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLockState();
    _loadAccount();
    _checkConnectivity();
    _startConnectivityTimer();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _connectivityTimer?.cancel();
      _connectivityTimer = null;
    } else if (state == AppLifecycleState.resumed) {
      _startConnectivityTimer();
      _checkConnectivity();
      unawaited(_triggerAutoSyncIfOnline());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = GlobalNavScope.controllerOf(context);
    if (controller != _navController) {
      _navController = controller;
      if (controller != null) {
        controller.bindImmediate(_buildGlobalNavActions());
      }
    }
  }

  PageRoute<T> _instantTabRoute<T>(Widget page) => PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => page,
    transitionDuration: const Duration(milliseconds: 130),
    reverseTransitionDuration: const Duration(milliseconds: 110),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );

  GlobalNavActions _buildGlobalNavActions() => GlobalNavActions(
    onDashboard: (navContext) {
      Navigator.of(navContext).popUntil((r) => r.isFirst);
      if (mounted) _refresh();
    },
    onProducts: (navContext) async {
      final ws = _workspace;
      if (ws == null) {
        _showComingSoon(
          navContext,
          'Products are unavailable in browser preview.',
          'Walang lokal na database sa browser preview.',
        );
        return;
      }
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      await nav.push(
        _instantTabRoute<void>(ProductsPage(ws, scanner: widget.scanner)),
      );
      if (mounted) _refresh();
    },
    onNewSale: (navContext) async {
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      checkout.reset();
      await nav.push(
        MaterialPageRoute<void>(
          builder: (_) => Selection(checkout, scanner: widget.scanner),
        ),
      );
      if (mounted) _refresh();
    },
    onCustomers: (navContext) async {
      final ws = _workspace;
      if (ws == null) {
        _showComingSoon(
          navContext,
          'Customer accounts are unavailable in browser preview.',
          'Walang lokal na database sa browser preview.',
        );
        return;
      }
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      await nav.push(
        _instantTabRoute<void>(
          CustomersPage(ws, checkout: checkout, scanner: widget.scanner),
        ),
      );
      if (mounted) _refresh();
    },
    onMore: (navContext) async {
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      await nav.push(
        _instantTabRoute<void>(
          Builder(
            builder: (pageContext) {
              final t = Language.of(pageContext);
              return DemoPage(
                title: t('More', 'Iba pa'),
                activeTab: AppTab.more,
                back: () => Navigator.pop(pageContext),
                child: ListTileTheme(
                  data: ListTileTheme.of(pageContext)
                      .copyWith(minTileHeight: 48),
                  child: _storeMenu(context, _workspace),
                ),
              );
            },
          ),
        ),
      );
      if (mounted) _refresh();
    },
  );

  Future<void> _loadAccount() async {
    final ws = _workspace;
    if (ws == null) return;
    try {
      final accountFuture = ws.getAccountBinding();
      final entitlementFuture = ws.getPlanEntitlement(isOnline: _isOnline);
      final productsFuture = ws.listProducts();
      final customersFuture = ws.listCustomers();
      final account = await accountFuture;
      final entitlement = await entitlementFuture;
      final products = await productsFuture;
      final customers = await customersFuture;
      if (!mounted) return;
      setState(() {
        _account = account;
        _entitlement = entitlement;
        _productCount = products.length;
        _inventoryAttentionCount = products
            .where((p) => p.needsInventoryAttention)
            .length;
        _customerCount = customers.length;
      });
    } catch (_) {
      // Non-fatal: keep previous UI state if local load fails transiently.
    }
  }

  String _businessDate(Language t, String date) {
    final day = DateTime.tryParse(date) ?? DateTime.now();
    final weekdays = t(
      'Mon Tue Wed Thu Fri Sat Sun',
      'Lun Mar Miy Huw Biy Sab Lin',
    ).split(' ');
    final months = t(
      'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec',
      'Ene Peb Mar Abr May Hun Hul Ago Set Okt Nob Dis',
    ).split(' ');
    return '${weekdays[day.weekday - 1]}, ${months[day.month - 1]} ${day.day}, ${day.year}';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _connectivityTimer?.cancel();
    if (_navController != null) {
      final c = _navController!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        c.setActions(null);
      });
    }
    super.dispose();
  }

  Future<void> _checkConnectivity() async {
    final online =
        await (widget.connectivityChecker ?? checkOnlineConnectivity)();
    if (!mounted) return;
    final changed = online != _isOnline;
    final becameOnline = online && !_isOnline;
    if (changed) {
      setState(() => _isOnline = online);
      unawaited(_loadAccount());
    }
    if (becameOnline) {
      unawaited(_triggerAutoSyncIfOnline());
    }
  }

  Future<void> _triggerAutoSyncIfOnline() async {
    if (!_isOnline || _autoSyncInFlight || !mounted) return;
    final ws = _workspace;
    if (ws == null) return;
    final now = DateTime.now();
    if (_lastAutoSyncAttempt != null &&
        now.difference(_lastAutoSyncAttempt!) < const Duration(seconds: 30)) {
      return;
    }
    _autoSyncInFlight = true;
    _lastAutoSyncAttempt = now;
    try {
      await SyncActivity.instance.track(
        () => ws.autoSyncIfEligible(_gateway, recordDailyPoint: true),
      );
    } catch (_) {
      // Non-blocking: offline or transient cloud failures never interrupt POS.
    } finally {
      _autoSyncInFlight = false;
    }
  }

  Future<void> _loadLockState() async {
    final ws = _workspace;
    if (ws == null) return;
    try {
      final cfg = await ws.getOwnerLockConfig();
      if (!mounted) return;
      setState(() {
        _lockConfig = cfg;
        _locked = cfg.enabled && cfg.hasPin;
      });
    } catch (_) {
      // Non-fatal: retain default state if lock config cannot be read.
    }
  }

  Future<DailySummary>? _loadSummary() {
    final workspace = _workspace;
    if (workspace != null) return workspace.dailySummary();
    final store = checkout.store;
    if (store == null) return null;
    return store.latest().then(
      (receipt) => DailySummary(businessDate: '', lastReceipt: receipt),
    );
  }

  void _refresh() {
    _checkConnectivity();
    _loadAccount();
    unawaited(_triggerAutoSyncIfOnline());
    if (checkout.store == null) return;
    setState(() {
      _summaryFuture = _loadSummary();
    });
  }

  void _showComingSoon(BuildContext context, String english, String filipino) {
    final t = Language.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t(english, filipino))));
  }

  @override
  Widget build(BuildContext context) {
    final nav = GlobalNavScope.controllerOf(context);
    if (nav != null && nav.value == null) {
      _navController = nav;
      nav.bindImmediate(_buildGlobalNavActions());
    }
    if (_locked && _lockConfig.enabled && _lockConfig.hasPin) {
      return OwnerLockOverlay(
        config: _lockConfig,
        biometric: widget.biometric,
        onUnlocked: () => setState(() => _locked = false),
      );
    }
    if (_summaryFuture == null) {
      return ValueListenableBuilder(
        valueListenable: checkout,
        builder: (context, _, _) => home(
          context,
          DailySummary(businessDate: '', lastReceipt: checkout.lastReceipt),
        ),
      );
    }
    return FutureBuilder<DailySummary>(
      future: _summaryFuture,
      builder: (context, snapshot) {
        final t = Language.of(context);
        if (snapshot.hasError) {
          return DemoPage(
            child: Center(
              child: ListView(
                shrinkWrap: true,
                children: [
                  Text(
                    t(
                      'Cannot open local sales. Check device storage and retry.',
                      'Hindi mabuksan ang mga benta. Tingnan ang espasyo at subukang muli.',
                    ),
                  ),
                  gap,
                  FilledButton(
                    onPressed: _refresh,
                    child: Text(t('Retry', 'Subukang muli')),
                  ),
                ],
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const DemoPage(child: SariLoadingView());
        }
        final data = snapshot.data ?? const DailySummary(businessDate: '');
        return ValueListenableBuilder(
          valueListenable: checkout,
          builder: (context, _, _) => home(
            context,
            DailySummary(
              businessDate: data.businessDate,
              saleCount: data.saleCount,
              salesTotal: data.salesTotal,
              knownProfit: data.knownProfit,
              unknownCostSales: data.unknownCostSales,
              expensesTotal: data.expensesTotal,
              inventoryLosses: data.inventoryLosses,
              cashMovement: data.cashMovement,
              openingCash: data.openingCash,
              closingCash: data.closingCash,
              gcashTotal: data.gcashTotal,
              mayaTotal: data.mayaTotal,
              ownerCapitalIn: data.ownerCapitalIn,
              ownerCashWithdrawals: data.ownerCashWithdrawals,
              withdrawalInKind: data.withdrawalInKind,
              outstandingUtang: data.outstandingUtang,
              lowStockCount: data.lowStockCount,
              lastReceipt: checkout.lastReceipt ?? data.lastReceipt,
            ),
          ),
        );
      },
    );
  }

  Widget _drawerSection(BuildContext context, String label) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
    child: Text(
      label,
      style: TextStyle(
        color: context.colors.textSecondary,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    ),
  );

  Widget _buildSubscriptionBadge(
    BuildContext context,
    PlanEntitlement ent, {
    required VoidCallback onTap,
  }) {
    final t = Language.of(context);
    final c = context.colors;
    final graceDays = ent.graceRemainingDays(DateTime.now());
    final (
      String label,
      Color bg,
      Color fg,
      Color? borderColor,
      IconData icon,
    ) = switch (ent.status) {
      PlanStatus.trialActive => (
        t('Premium - Free Trial', 'Premium - Libreng Trial'),
        c.badgeBg,
        c.badgeFg,
        null,
        Icons.workspace_premium_outlined,
      ),
      PlanStatus.paidActive => (
        t('Premium', 'Premium'),
        c.primarySoft,
        c.primaryStrong,
        c.primary.withValues(alpha: 0.35),
        Icons.verified_outlined,
      ),
      PlanStatus.trialGrace || PlanStatus.paidGrace => (
        graceDays == 1
            ? t('Premium - 1 Day left', 'Premium - 1 Araw na lang')
            : t(
                'Premium - $graceDays Days left',
                'Premium - $graceDays Araw na lang',
              ),
        c.warningSoft,
        c.warning,
        c.warning.withValues(alpha: 0.35),
        Icons.schedule_outlined,
      ),
      PlanStatus.trialExpired ||
      PlanStatus.paidExpired ||
      PlanStatus.setupIncomplete => (
        t('Free', 'Free'),
        c.elevatedSurface,
        c.textSecondary,
        c.border,
        Icons.person_outline,
      ),
    };

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: const ValueKey('drawer-subscription-badge'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: borderColor != null ? Border.all(color: borderColor) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: fg),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: fg,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountBadge(
    BuildContext context,
    int count, {
    required Key key,
    bool danger = false,
  }) {
    final c = context.colors;
    return Container(
      key: key,
      constraints: const BoxConstraints(minWidth: 28),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: danger ? c.danger : c.primarySoft,
        borderRadius: BorderRadius.circular(12),
        border: danger
            ? null
            : Border.all(color: c.primary.withValues(alpha: 0.28)),
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: danger
              ? (Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF450A0A)
                    : Colors.white)
              : c.primaryStrong,
          fontSize: 12,
          fontWeight: FontWeight.w800,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  Widget _storeMenu(BuildContext context, StoreWorkspace? workspace) {
    final t = Language.of(context);
    final c = context.colors;
    Future<void> openRoute(Widget page) async {
      Navigator.pop(context);
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
      if (mounted) _refresh();
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: corners,
                ),
                child: Icon(Icons.storefront, color: c.primary, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      (_account?.storeName.trim().isNotEmpty ?? false)
                          ? _account!.storeName.trim()
                          : 'Sari POS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      t('Store ledger', 'Talaan ng tindahan'),
                      style: TextStyle(color: c.textSecondary, fontSize: 11.5),
                    ),
                    if (workspace != null && _entitlement != null) ...[
                      const SizedBox(height: 6),
                      _buildSubscriptionBadge(
                        context,
                        _entitlement!,
                        onTap: () => openRoute(
                          SubscriptionPlanPage(workspace, gateway: _gateway),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        _drawerSection(context, t('STORE', 'TINDAHAN')),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-products'),
            leading: Icon(Icons.inventory_2_outlined, color: c.primary),
            title: Text(
              t('Products', 'Paninda'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            trailing: (_productCount ?? 0) > 0
                ? _buildCountBadge(
                    context,
                    _productCount!,
                    key: const ValueKey('drawer-products-count'),
                  )
                : null,
            onTap: () =>
                openRoute(ProductsPage(workspace, scanner: widget.scanner)),
          ),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-inventory'),
            leading: Icon(Icons.warehouse_outlined, color: c.primary),
            title: Text(
              t('Inventory', 'Imbentaryo'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            trailing: (_inventoryAttentionCount ?? 0) > 0
                ? _buildCountBadge(
                    context,
                    _inventoryAttentionCount!,
                    key: const ValueKey('drawer-inventory-attention-count'),
                    danger: true,
                  )
                : null,
            onTap: () => openRoute(InventoryPage(workspace)),
          ),
        ListTile(
          key: const ValueKey('shortcut-utang'),
          leading: Icon(Icons.people_outline, color: c.primary),
          title: Text(
            t('Customers', 'Mga Suki'),
            style: context.strongStyle.copyWith(fontSize: 16),
          ),
          trailing: workspace != null && (_customerCount ?? 0) > 0
              ? _buildCountBadge(
                  context,
                  _customerCount!,
                  key: const ValueKey('drawer-customers-count'),
                )
              : null,
          onTap: workspace == null
              ? () {
                  Navigator.pop(context);
                  _showComingSoon(
                    context,
                    'Customer accounts are unavailable in browser preview.',
                    'Walang lokal na database sa browser preview.',
                  );
                }
              : () => openRoute(
                  CustomersPage(
                    workspace,
                    checkout: checkout,
                    scanner: widget.scanner,
                  ),
                ),
        ),
        ListTile(
          key: const ValueKey('shortcut-expenses'),
          leading: Icon(Icons.receipt_long_outlined, color: c.primary),
          title: Text(
            t('Expenses', 'Gastos'),
            style: context.strongStyle.copyWith(fontSize: 16),
          ),
          onTap: workspace == null
              ? () {
                  Navigator.pop(context);
                  _showComingSoon(
                    context,
                    'Expense recording is unavailable in browser preview.',
                    'Walang lokal na database sa browser preview.',
                  );
                }
              : () => openRoute(ExpensesPage(workspace)),
        ),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-drawer'),
            leading: Icon(
              Icons.account_balance_wallet_outlined,
              color: c.primary,
            ),
            title: Text(
              t('Cash Drawer', 'Cash Drawer'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            onTap: () => openRoute(CashDrawerPage(workspace)),
          ),
        const Divider(height: 16),
        _drawerSection(context, t('RECORDS', 'MGA ULAT')),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-analytics'),
            leading: Icon(Icons.insights_outlined, color: c.primary),
            title: Text(
              t('Analytics', 'Analytics'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            trailing: (_entitlement != null && !_entitlement!.isPremium)
                ? Container(
                    key: const ValueKey('drawer-analytics-premium-badge'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_outline, size: 11, color: c.badgeFg),
                        const SizedBox(width: 3),
                        Text(
                          t('Premium', 'Premium'),
                          style: TextStyle(
                            color: c.badgeFg,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
            onTap: () => openRoute(AnalyticsPage(workspace, gateway: _gateway)),
          ),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-reports'),
            leading: Icon(Icons.bar_chart_outlined, color: c.primary),
            title: Text(
              t('Reports', 'Mga Ulat'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            onTap: () => openRoute(ReportsPage(workspace)),
          ),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-history'),
            leading: Icon(Icons.history, color: c.primary),
            title: Text(
              t('History', 'Kasaysayan'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            onTap: () => openRoute(HistoryPage(workspace)),
          ),
        const Divider(height: 16),
        _drawerSection(context, t('APP', 'APP')),
        if (workspace != null)
          ListTile(
            key: const ValueKey('shortcut-settings'),
            leading: Icon(Icons.settings_outlined, color: c.primary),
            title: Text(
              t('Settings', 'Mga Setting'),
              style: context.strongStyle.copyWith(fontSize: 16),
            ),
            onTap: () async {
              Navigator.pop(context);
              await Navigator.push<bool>(
                context,
                MaterialPageRoute<bool>(
                  builder: (_) => SettingsPage(
                    workspace,
                    gateway: _gateway,
                    biometric: widget.biometric,
                    onLockNow: () {
                      if (mounted) setState(() => _locked = true);
                    },
                    onSignedOut: widget.onSignedOut,
                  ),
                ),
              );
              final cfg = await workspace.getOwnerLockConfig();
              if (!mounted) return;
              setState(() => _lockConfig = cfg);
              _refresh();
            },
          ),
      ],
    );
  }

  Widget home(BuildContext context, DailySummary summary) {
    final t = Language.of(context);
    final c = context.colors;
    final workspace = _workspace;
    final compact = MediaQuery.sizeOf(context).height < 700;
    final narrow = MediaQuery.sizeOf(context).width < 360;
    Future<void> open(Widget page) async {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
      if (mounted) _refresh();
    }

    return DemoPage(
      header: Column(
        key: const ValueKey('dashboard-header'),
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (_account?.storeName.trim().isNotEmpty ?? false)
                ? _account!.storeName.trim()
                : 'Dashboard',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.strongStyle.copyWith(fontSize: 17),
          ),
          Text(
            _businessDate(t, summary.businessDate),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.captionStyle,
          ),
        ],
      ),
      activeTab: AppTab.dashboard,
      trailing: IconButton(
        key: const ValueKey('connectivity-indicator'),
        onPressed: _checkConnectivity,
        tooltip: _isOnline ? t('Online', 'Online') : t('Offline', 'Offline'),
        icon: Icon(
          _isOnline ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
          color: _isOnline ? c.primary : c.textMuted,
          size: 24,
        ),
      ),
      child: RefreshIndicator(
        onRefresh: () async {
          _refresh();
          await _summaryFuture;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 4, bottom: 56),
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: corners,
                boxShadow: context.cardShadow,
              ),
              child: Material(
                key: const ValueKey('dashboard-sales-hero'),
                color: c.heroBg,
                borderRadius: corners,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: workspace == null
                      ? null
                      : () => open(AnalyticsPage(workspace, gateway: _gateway)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        flex: (compact || narrow) ? 70 : 62,
                        child: Padding(
                          padding: compact
                              ? const EdgeInsets.fromLTRB(12, 8, 0, 8)
                              : const EdgeInsets.fromLTRB(16, 14, 0, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t("Today's sales", 'Benta ngayong araw'),
                                style: TextStyle(
                                  color: c.onHero,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              MoneyText(
                                pesos(summary.salesTotal),
                                style: context.displayStyle.copyWith(
                                  color: c.onHero,
                                  fontSize: compact ? 27 : 32,
                                ),
                              ),
                              SizedBox(height: compact ? 3 : 8),
                              Wrap(
                                spacing: compact ? 4 : 8,
                                runSpacing: 5,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    t(
                                      '${summary.saleCount} ${summary.saleCount == 1 ? 'sale' : 'sales'}',
                                      '${summary.saleCount} benta',
                                    ),
                                    style: TextStyle(
                                      color: c.onHero,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (workspace != null)
                                    Container(
                                      key: const ValueKey(
                                        'dashboard-analytics-cue',
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.onHero.withValues(alpha: .16),
                                        borderRadius: controlCorners,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              'Analytics',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: c.onHero,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.chevron_right,
                                            size: 15,
                                            color: c.onHero,
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        flex: (compact || narrow) ? 30 : 38,
                        child: const AspectRatio(
                          aspectRatio: 1.35,
                          child: FittedBox(
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            clipBehavior: Clip.hardEdge,
                            child: SizedBox(
                              width: 320,
                              height: 170,
                              child: SariStorefrontArtwork(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: t('Known profit', 'Tubo'),
                      value: pesos(summary.operatingProfit),
                      icon: Icons.trending_up_rounded,
                      iconColor: c.primary,
                      iconBg: c.primarySoft,
                      subtitle: summary.hasMissingCosts
                          ? t(
                              '${pesos(summary.unknownCostSales)} missing cost',
                              '${pesos(summary.unknownCostSales)} walang puhunan',
                            )
                          : summary.inventoryLosses > 0
                          ? t(
                              'Includes ${pesos(summary.inventoryLosses)} stock loss',
                              'May ${pesos(summary.inventoryLosses)} lugi sa stock',
                            )
                          : null,
                      onTap: workspace == null
                          ? null
                          : () => open(ReportsPage(workspace)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: t('Expenses', 'Gastos'),
                      value: pesos(summary.expensesTotal),
                      icon: Icons.receipt_long_outlined,
                      iconColor: c.info,
                      iconBg: c.infoSoft,
                      onTap: workspace == null
                          ? null
                          : () => open(ExpensesPage(workspace)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: summary.hasOpeningCash
                          ? t('Expected cash', 'Inaasahang cash')
                          : t('Cash movement', 'Galaw ng cash'),
                      value: summary.hasOpeningCash
                          ? pesos(summary.expectedCash!)
                          : signedPesos(summary.cashMovement),
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: c.primary,
                      iconBg: c.primarySoft,
                      subtitle: summary.hasOpeningCash
                          ? null
                          : t('No opening cash', 'Walang panukli'),
                      onTap: workspace == null
                          ? null
                          : () => open(CashDrawerPage(workspace)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: t('Utang', 'Utang'),
                      value: pesos(summary.outstandingUtang),
                      icon: Icons.assignment_outlined,
                      iconColor: c.warning,
                      iconBg: c.warningSoft,
                      onTap: workspace == null
                          ? null
                          : () => open(
                              CustomersPage(
                                workspace,
                                checkout: checkout,
                                scanner: widget.scanner,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),

            if (workspace != null) ...[
              SizedBox(height: compact ? 8 : 14),
              Text(
                t('Quick actions', 'Mga mabilisang gawain'),
                style: context.strongStyle,
              ),
              gap,
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SariActionTile(
                        key: const ValueKey('quick-collect'),
                        label: t('Collect utang', 'Maningil'),
                        icon: Icons.payments_outlined,
                        onTap: () => open(
                          CustomersPage(
                            workspace,
                            checkout: checkout,
                            scanner: widget.scanner,
                          ),
                        ),
                      ),
                    ),
                    gap,
                    Expanded(
                      child: SariActionTile(
                        key: const ValueKey('quick-expense'),
                        label: t('Add expense', 'Mag-gastos'),
                        icon: Icons.receipt_long_outlined,
                        onTap: () => open(ExpensesPage(workspace)),
                      ),
                    ),
                    gap,
                    Expanded(
                      child: SariActionTile(
                        key: const ValueKey('quick-receive'),
                        label: t('Receive stock', 'Tanggap stock'),
                        icon: Icons.inventory_2_outlined,
                        onTap: () => open(ReceiveStockPage(workspace)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (summary.lowStockCount > 0 && workspace != null) ...[
              const SizedBox(height: 12),
              Material(
                color: c.warningSoft,
                borderRadius: corners,
                child: InkWell(
                  key: const ValueKey('low-stock-alert'),
                  borderRadius: corners,
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => InventoryPage(
                          workspace,
                          initialFilter: InventoryFilter.attention,
                        ),
                      ),
                    );
                    if (mounted) _refresh();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: c.warning),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(
                              '${summary.lowStockCount} low-stock ${summary.lowStockCount == 1 ? 'item' : 'items'}',
                              '${summary.lowStockCount} panindang mababa ang stock',
                            ),
                            style: TextStyle(
                              color: c.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: c.warning),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            if (summary.hasDigitalReceipts) ...[
              const SizedBox(height: 12),
              Container(
                key: const ValueKey('digital-receipts-card'),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: corners,
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('Digital receipts', 'Bayad sa e-wallet'),
                      style: context.strongStyle,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'GCash ${pesos(summary.gcashTotal)}',
                            style: TextStyle(
                              color: c.info,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Maya ${pesos(summary.mayaTotal)}',
                            style: TextStyle(
                              color: c.info,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      t(
                        'Totals only · no wallet balance',
                        'Kabuuan lang · walang wallet balance',
                      ),
                      style: TextStyle(color: c.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            if (summary.lastReceipt case final receipt?) ...[
              const SizedBox(height: 14),
              Text(
                t('Latest sale', 'Huling benta'),
                style: context.strongStyle,
              ),
              gap,
              Material(
                color: c.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: corners,
                  side: BorderSide(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: const ValueKey('latest-sale'),
                  title: Text(
                    t(
                      'Sale #${receipt.sequence}',
                      'Benta #${receipt.sequence}',
                    ),
                  ),
                  subtitle: workspace == null
                      ? null
                      : Text(t('View history', 'Kasaysayan')),
                  trailing: MoneyText(
                    pesos(receipt.total),
                    style: context.strongStyle,
                  ),
                  onTap: workspace == null
                      ? null
                      : () => open(HistoryPage(workspace)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.subtitle,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final compact = MediaQuery.sizeOf(context).height < 700;
    return Container(
      decoration: BoxDecoration(
        borderRadius: corners,
        boxShadow: context.cardShadow,
      ),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: corners,
          side: BorderSide(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 66 : 80),
            padding: EdgeInsets.symmetric(
              horizontal: 10,
              vertical: compact ? 6 : 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: innerCorners,
                      ),
                      child: Icon(icon, color: iconColor, size: 16),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        label,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                MoneyText(value, style: context.kpiAmountStyle),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: context.captionStyle),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
