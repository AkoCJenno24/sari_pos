import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/design.dart';
import '../../core/connectivity_native.dart'
    if (dart.library.html) '../../core/connectivity_web.dart';
import '../../core/money.dart';
import '../../l10n/language.dart';
import '../catalog/application/barcode_scanner.dart';
import '../catalog/application/store_workspace.dart';
import '../catalog/presentation/products_page.dart';
import '../checkout/application/checkout.dart';
import '../checkout/presentation/selection.dart';
import '../cloud/application/cloud_gateway.dart';
import '../cloud/domain/backup_and_account.dart';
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
  });
  final Checkout checkout;
  final BarcodeScanner scanner;
  final BiometricAuthenticator biometric;
  final CloudGateway? cloudGateway;
  final VoidCallback? onSignedOut;
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  Checkout get checkout => widget.checkout;
  late final CloudGateway _gateway =
      widget.cloudGateway ?? SimulatedCloudGateway();
  StoreWorkspace? get _workspace => checkout.store is StoreWorkspace
      ? checkout.store as StoreWorkspace
      : null;

  late Future<DailySummary>? _summaryFuture = _loadSummary();
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);
  AccountBinding? _account;
  bool _locked = false;
  bool _isOnline = false;
  bool _autoSyncInFlight = false;
  DateTime? _lastAutoSyncAttempt;
  Timer? _connectivityTimer;
  GlobalNavController? _navController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadLockState();
    _loadAccount();
    _checkConnectivity();
    _connectivityTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _checkConnectivity(),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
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
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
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
      await nav.push(_instantTabRoute<void>(ProductsPage(ws)));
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
    onSettings: (navContext) async {
      final ws = _workspace;
      if (ws == null) {
        _showComingSoon(
          navContext,
          'Settings are unavailable in browser preview.',
          'Walang lokal na database sa browser preview.',
        );
        return;
      }
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      await nav.push<bool>(
        _instantTabRoute<bool>(
          SettingsPage(
            ws,
            gateway: _gateway,
            biometric: widget.biometric,
            onLockNow: () {
              if (mounted) setState(() => _locked = true);
            },
            onSignedOut: widget.onSignedOut,
          ),
        ),
      );
      final cfg = await ws.getOwnerLockConfig();
      if (!mounted) return;
      setState(() => _lockConfig = cfg);
      _refresh();
    },
  );

  Future<void> _loadAccount() async {
    final ws = _workspace;
    if (ws == null) return;
    final account = await ws.getAccountBinding();
    if (!mounted) return;
    setState(() => _account = account);
  }

  String _greeting(Language t) {
    final hour = DateTime.now().hour;
    final base = hour < 12
        ? t('Good morning', 'Magandang umaga')
        : hour < 18
        ? t('Good afternoon', 'Magandang hapon')
        : t('Good evening', 'Magandang gabi');
    final owner = _account?.ownerName.trim() ?? '';
    return owner.isNotEmpty ? '$base, $owner!' : '$base!';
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
    final online = await checkOnlineConnectivity();
    if (!mounted) return;
    final becameOnline = online && !_isOnline;
    if (online != _isOnline) {
      setState(() => _isOnline = online);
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
      await ws.autoSyncIfEligible(_gateway, recordDailyPoint: true);
    } catch (_) {
      // Non-blocking: offline or transient cloud failures never interrupt POS.
    } finally {
      _autoSyncInFlight = false;
    }
  }

  Future<void> _loadLockState() async {
    final ws = _workspace;
    if (ws == null) return;
    final cfg = await ws.getOwnerLockConfig();
    if (!mounted) return;
    setState(() {
      _lockConfig = cfg;
      _locked = cfg.enabled && cfg.hasPin;
    });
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
          return const DemoPage(
            child: Center(child: CircularProgressIndicator()),
          );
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

  Widget _buildDrawer(BuildContext context, StoreWorkspace? workspace) {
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

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
              child: Row(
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
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 11.5,
                          ),
                        ),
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
                onTap: () => openRoute(ProductsPage(workspace)),
              ),
            ListTile(
              key: const ValueKey('shortcut-utang'),
              leading: Icon(Icons.people_outline, color: c.primary),
              title: Text(
                t('Customers', 'Mga Suki'),
                style: context.strongStyle.copyWith(fontSize: 16),
              ),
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
        ),
      ),
    );
  }

  Widget home(BuildContext context, DailySummary summary) {
    final t = Language.of(context);
    final c = context.colors;
    final workspace = _workspace;

    return DemoPage(
      title: t('Dashboard', 'Dashboard'),
      activeTab: AppTab.dashboard,
      drawer: _buildDrawer(context, workspace),
      trailing: IconButton(
        key: const ValueKey('connectivity-indicator'),
        onPressed: _checkConnectivity,
        tooltip: _isOnline ? t('Online', 'Online') : t('Offline', 'Offline'),
        icon: Icon(
          Icons.offline_bolt_outlined,
          color: _isOnline ? c.primary : c.textMuted,
          size: 26,
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 56),
        children: [
          Padding(
            key: const ValueKey('dashboard-greeting'),
            padding: const EdgeInsets.fromLTRB(2, 2, 2, 10),
            child: Text(
              _greeting(t),
              style: context.strongStyle.copyWith(fontSize: 20),
            ),
          ),
          Container(
            decoration: BoxDecoration(color: c.primary, borderRadius: corners),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Text(
                  t("Today's sales", 'Benta ngayong araw'),
                  style: TextStyle(
                    color: c.onPrimary.withValues(alpha: 0.85),
                    fontSize: 16,
                  ),
                ),
                MoneyText(
                  pesos(summary.salesTotal),
                  style: context.amountStyle.copyWith(
                    color: c.onPrimary,
                    fontSize: 34,
                  ),
                ),
                Text(
                  t(
                    '${summary.saleCount} ${summary.saleCount == 1 ? 'sale' : 'sales'}',
                    '${summary.saleCount} benta',
                  ),
                  style: TextStyle(
                    color: c.onPrimary.withValues(alpha: 0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                AspectRatio(
                  aspectRatio: 2.6,
                  child: CustomPaint(painter: _Shop(c)),
                ),
              ],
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
                        : t('Today', 'Ngayong araw'),
                    onTap: workspace == null
                        ? null
                        : () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ReportsPage(workspace),
                              ),
                            );
                            if (mounted) _refresh();
                          },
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
                    subtitle: t('Today', 'Ngayong araw'),
                    onTap: workspace == null
                        ? null
                        : () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ExpensesPage(workspace),
                              ),
                            );
                            if (mounted) _refresh();
                          },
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
                        ? t('Drawer open', 'Bukas ang drawer')
                        : t('No opening cash', 'Walang panukli'),
                    onTap: workspace == null
                        ? null
                        : () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => CashDrawerPage(workspace),
                              ),
                            );
                            if (mounted) _refresh();
                          },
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
                    subtitle: t('Outstanding', 'Kabuuan'),
                    onTap: workspace == null
                        ? null
                        : () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => CustomersPage(
                                  workspace,
                                  checkout: checkout,
                                  scanner: widget.scanner,
                                ),
                              ),
                            );
                            if (mounted) _refresh();
                          },
                  ),
                ),
              ],
            ),
          ),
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
                      builder: (_) =>
                          ProductsPage(workspace, initialLowStockOnly: true),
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
        ],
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
    required this.subtitle,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: corners,
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: iconColor, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              MoneyText(
                value,
                style: context.strongStyle.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// A small storefront drawn locally so the demo needs no downloaded artwork.
class _Shop extends CustomPainter {
  const _Shop(this.colors);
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
  bool shouldRepaint(_Shop oldDelegate) => oldDelegate.colors != colors;
}
