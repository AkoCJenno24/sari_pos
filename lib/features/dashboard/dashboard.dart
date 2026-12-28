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
import '../checkout/application/sale_store.dart';
import '../checkout/presentation/selection.dart';
import '../cloud/application/cloud_gateway.dart';
import '../cloud/domain/backup_and_account.dart';
import '../cloud/domain/plan_entitlements.dart';
import '../cloud/presentation/cloud_backup_page.dart';
import '../cloud/presentation/subscription_plan_page.dart';
import '../customers/domain/customer.dart';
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
  DailySummary? _cachedSummary;
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);
  AccountBinding? _account;
  PlanEntitlement? _entitlement;
  RecoveryState _recovery = const RecoveryState();
  int? _inventoryAttentionCount;
  bool _locked = false;
  bool _isOnline = false;
  bool _autoSyncInFlight = false;
  bool _dismissedMorningPrompt = false;
  AppTab _activeTab = AppTab.dashboard;
  bool _productsMounted = false;
  bool _customersMounted = false;
  bool _moreMounted = false;
  DateTime? _lastAutoSyncAttempt;
  Timer? _connectivityTimer;
  GlobalNavController? _navController;
  final ValueNotifier<int> _moreMenuTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _productsTick = ValueNotifier<int>(0);
  final ValueNotifier<int> _customersTick = ValueNotifier<int>(0);

  int get _activeTabIndex => switch (_activeTab) {
    AppTab.dashboard => 0,
    AppTab.products => 1,
    AppTab.customers => 2,
    AppTab.more || AppTab.settings => 3,
  };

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

  GlobalNavActions _buildGlobalNavActions() => GlobalNavActions(
    productsAvailable: _workspace != null,
    customersAvailable: _workspace != null,
    onDashboard: (navContext) {
      ScaffoldMessenger.maybeOf(navContext)?.hideCurrentSnackBar();
      Navigator.of(navContext).popUntil((r) => r.isFirst);
      if (!mounted) return;
      if (_activeTab != AppTab.dashboard) {
        setState(() => _activeTab = AppTab.dashboard);
      }
      _refresh();
    },
    onProducts: (navContext) {
      ScaffoldMessenger.maybeOf(navContext)?.hideCurrentSnackBar();
      final ws = _workspace;
      if (ws == null) {
        _showComingSoon(
          navContext,
          'Products are unavailable in browser preview.',
          'Walang lokal na database sa browser preview.',
        );
        return;
      }
      Navigator.of(navContext).popUntil((r) => r.isFirst);
      if (!mounted) return;
      final alreadyMounted = _productsMounted;
      setState(() {
        _productsMounted = true;
        _activeTab = AppTab.products;
      });
      if (alreadyMounted) _productsTick.value++;
    },
    onNewSale: (navContext) async {
      ScaffoldMessenger.maybeOf(navContext)?.hideCurrentSnackBar();
      final nav = Navigator.of(navContext);
      nav.popUntil((r) => r.isFirst);
      checkout.reset();
      await nav.push(
        MaterialPageRoute<void>(
          builder: (_) => Selection(checkout, scanner: widget.scanner),
        ),
      );
      if (!mounted) return;
      _refresh();
      if (_productsMounted) _productsTick.value++;
      if (_customersMounted) _customersTick.value++;
    },
    onCustomers: (navContext) {
      ScaffoldMessenger.maybeOf(navContext)?.hideCurrentSnackBar();
      final ws = _workspace;
      if (ws == null) {
        _showComingSoon(
          navContext,
          'Customer accounts are unavailable in browser preview.',
          'Walang lokal na database sa browser preview.',
        );
        return;
      }
      Navigator.of(navContext).popUntil((r) => r.isFirst);
      if (!mounted) return;
      final alreadyMounted = _customersMounted;
      setState(() {
        _customersMounted = true;
        _activeTab = AppTab.customers;
      });
      if (alreadyMounted) _customersTick.value++;
    },
    onMore: (navContext) {
      ScaffoldMessenger.maybeOf(navContext)?.hideCurrentSnackBar();
      Navigator.of(navContext).popUntil((r) => r.isFirst);
      if (!mounted) return;
      setState(() {
        _moreMounted = true;
        _activeTab = AppTab.more;
      });
      _refresh();
    },
  );

  Future<void> _loadAccount() async {
    final ws = _workspace;
    if (ws == null) return;
    try {
      final accountFuture = ws.getAccountBinding();
      final entitlementFuture = ws.getPlanEntitlement(isOnline: _isOnline);
      final recoveryFuture = ws.getRecoveryState();
      final account = await accountFuture;
      final entitlement = await entitlementFuture;
      final recovery = await recoveryFuture;
      if (!mounted) return;
      setState(() {
        _account = account;
        _entitlement = entitlement;
        _recovery = recovery;
      });
      _moreMenuTick.value++;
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
    _moreMenuTick.dispose();
    _productsTick.dispose();
    _customersTick.dispose();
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

  Future<void> _onConnectivityTap() async {
    await _checkConnectivity();
    final ws = _workspace;
    var recovery = _recovery;
    if (ws != null) {
      try {
        recovery = await ws.getRecoveryState();
        if (mounted) {
          setState(() => _recovery = recovery);
        }
      } catch (_) {
        // Non-fatal: fall back to last known recovery state.
      }
    }
    if (!mounted) return;
    final t = Language.of(context);
    final String statusText;
    if (_isOnline) {
      if (ws == null) {
        statusText = t('Online', 'Online');
      } else if (recovery.hasPendingChanges) {
        final count = recovery.pendingCount;
        statusText = t(
          'Online · $count pending ${count == 1 ? 'change' : 'changes'}',
          'Online · $count hindi pa naka-backup',
        );
      } else if (recovery.hasBackup) {
        statusText = t(
          'Online · All changes backed up',
          'Online · Naka-backup ang lahat',
        );
      } else {
        statusText = t(
          'Online · Cloud backup ready',
          'Online · Handa ang cloud backup',
        );
      }
    } else {
      if (ws != null && recovery.hasPendingChanges) {
        final count = recovery.pendingCount;
        statusText = t(
          'Offline · $count pending · Checkout works offline',
          'Offline · $count hindi pa naka-backup · Gumagana ang benta',
        );
      } else {
        statusText = t(
          'Offline · Checkout works normally',
          'Offline · Gumagana pa rin ang benta',
        );
      }
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text(statusText),
        action: ws == null
            ? null
            : SnackBarAction(
                label: t('Backup', 'Backup'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CloudBackupPage(ws, gateway: _gateway),
                    ),
                  );
                  if (mounted) _refresh();
                },
              ),
      ),
    );
  }

  Future<DailySummary>? _loadSummary() {
    final workspace = _workspace;
    if (workspace != null) {
      return workspace.dailySummary().then((summary) {
        _cachedSummary = summary;
        _inventoryAttentionCount = summary.inventoryAttentionCount;
        _moreMenuTick.value++;
        return summary;
      });
    }
    final store = checkout.store;
    if (store == null) return null;
    return store.latest().then((receipt) {
      final summary = DailySummary(businessDate: '', lastReceipt: receipt);
      _cachedSummary = summary;
      return summary;
    });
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

  Future<void> _pullToRefresh() async {
    final accountFuture = _loadAccount();
    unawaited(_checkConnectivity());
    unawaited(_triggerAutoSyncIfOnline());
    Future<DailySummary>? summaryFuture;
    if (checkout.store != null) {
      summaryFuture = _loadSummary();
      setState(() {
        _summaryFuture = summaryFuture;
      });
    }
    await Future.wait([
      accountFuture,
      if (summaryFuture != null)
        summaryFuture.then<void>((_) {}).catchError((_) {}),
    ]);
  }

  Widget _buildDashboardHeader(
    BuildContext context,
    Language t,
    String businessDate,
  ) => Column(
    key: const ValueKey('dashboard-header'),
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        (_account?.storeName.trim().isNotEmpty ?? false)
            ? _account!.storeName.trim()
            : 'Sari POS',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.strongStyle.copyWith(fontSize: 19),
      ),
      Text(
        _businessDate(t, businessDate),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.captionStyle,
      ),
    ],
  );

  Widget _buildConnectivityButton(BuildContext context, Language t) {
    final c = context.colors;
    final hasPending = _workspace != null && _recovery.hasPendingChanges;
    final pendingCount = _recovery.pendingCount;
    final String tooltip;
    if (_isOnline) {
      tooltip = hasPending
          ? t(
              'Online · $pendingCount pending ${pendingCount == 1 ? 'change' : 'changes'}',
              'Online · $pendingCount hindi pa naka-backup',
            )
          : t('Online', 'Online');
    } else {
      tooltip = hasPending
          ? t(
              'Offline · $pendingCount pending ${pendingCount == 1 ? 'change' : 'changes'}',
              'Offline · $pendingCount hindi pa naka-backup',
            )
          : t('Offline', 'Offline');
    }
    final IconData connIcon;
    final Color connColor;
    if (_isOnline) {
      connIcon = hasPending
          ? Icons.cloud_upload_outlined
          : Icons.cloud_done_outlined;
      connColor = hasPending ? c.warning : c.primary;
    } else {
      connIcon = Icons.cloud_off_outlined;
      connColor = c.textSecondary;
    }
    return IconButton(
      key: const ValueKey('connectivity-indicator'),
      onPressed: _onConnectivityTap,
      tooltip: tooltip,
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(connIcon, color: connColor, size: 24),
          if (hasPending)
            Positioned(
              right: -2,
              top: -2,
              child: ExcludeSemantics(
                child: Container(
                  key: const ValueKey('connectivity-pending-dot'),
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: c.warning,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.background, width: 1.5),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showDailyTotalsGuide(BuildContext context) async {
    final t = Language.of(context);
    final c = context.colors;
    Widget row(
      IconData icon,
      Color iconColor,
      Color iconBg,
      String title,
      String body,
    ) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: innerCorners,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.strongStyle.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: context.captionStyle.copyWith(
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: SingleChildScrollView(
            child: Column(
              key: const ValueKey('daily-totals-guide-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('How daily totals work', 'Paano kinukwenta ang mga numero'),
                  style: context.titleStyle,
                ),
                const SizedBox(height: 12),
                row(
                  Icons.storefront_outlined,
                  c.primaryStrong,
                  c.primarySoft,
                  t("Today's sales", 'Benta ngayong araw'),
                  t(
                    'All completed sales today across Cash, GCash, Maya, and Utang, minus returned items.',
                    'Lahat ng nakumpletong benta ngayong araw sa Cash, GCash, Maya, at Utang, bawas ang mga naibalik.',
                  ),
                ),
                row(
                  Icons.trending_up_rounded,
                  c.primary,
                  c.primarySoft,
                  t('Net profit', 'Malinis na tubo'),
                  t(
                    'Known sales margin minus expenses and damaged, expired, or missing stock. Sales missing cost are flagged in amber.',
                    'Kilalang tubo mula sa benta bawas ang gastos at lugi sa stock. Naka-amber ang benta na walang puhunan.',
                  ),
                ),
                row(
                  Icons.account_balance_wallet_outlined,
                  c.primary,
                  c.primarySoft,
                  t('Drawer cash & Cash flow', 'Cash sa kaha at Galaw ng cash'),
                  t(
                    'Tracks physical cash only. Utang and e-wallet sales do not add drawer cash until paid in cash.',
                    'Pisikal na cash lang ang binibilang. Hindi ito nadaragdagan ng utang o e-wallet hangga’t hindi bayad ng cash.',
                  ),
                ),
                row(
                  Icons.assignment_outlined,
                  c.warning,
                  c.warningSoft,
                  t('Utang', 'Utang'),
                  t(
                    'Total unpaid suki balances across all days. Collecting utang adds to cash or e-wallet without inflating today’s sales.',
                    'Kabuuang hindi pa bayad ng mga suki. Ang paniningil ay dagdag sa cash o e-wallet ngunit hindi dagdag sa benta.',
                  ),
                ),
                const SizedBox(height: 4),
                FilledButton(
                  key: const ValueKey('daily-totals-guide-close'),
                  onPressed: () => Navigator.pop(sheet),
                  child: Text(t('Got it', 'Naintindihan')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String english, String filipino) {
    final t = Language.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t(english, filipino))));
  }

  Widget _buildMoreTab(BuildContext context) => ListenableBuilder(
    listenable: _moreMenuTick,
    builder: (pageContext, _) {
      final t = Language.of(pageContext);
      final menu = ListTileTheme(
        data: ListTileTheme.of(pageContext).copyWith(minTileHeight: 48),
        child: _storeMenu(pageContext, _workspace),
      );
      return DemoPage(
        title: t('More', 'Iba pa'),
        activeTab: AppTab.more,
        child: LayoutBuilder(
          builder: (_, constraints) => constraints.maxWidth > 640
              ? Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: menu,
                  ),
                )
              : menu,
        ),
      );
    },
  );

  Widget _buildDashboardTab(BuildContext context) {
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
        if (snapshot.hasError && _cachedSummary == null) {
          return DemoPage(
            header: _buildDashboardHeader(context, t, ''),
            activeTab: AppTab.dashboard,
            trailing: _buildConnectivityButton(context, t),
            child: SariEmptyState(
              icon: Icons.error_outline_rounded,
              title: t(
                'Cannot open local sales',
                'Hindi mabuksan ang mga benta',
              ),
              subtitle: t(
                'Check device storage and retry.',
                'Tingnan ang espasyo at subukang muli.',
              ),
              actionLabel: t('Retry', 'Subukang muli'),
              onAction: _refresh,
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done &&
            _cachedSummary == null) {
          return DemoPage(
            header: _buildDashboardHeader(context, t, ''),
            activeTab: AppTab.dashboard,
            trailing: _buildConnectivityButton(context, t),
            child: const SariLoadingView(),
          );
        }
        final data =
            snapshot.data ??
            _cachedSummary ??
            const DailySummary(businessDate: '');
        final refreshFailed = snapshot.hasError && _cachedSummary != null;
        return ValueListenableBuilder(
          valueListenable: checkout,
          builder: (context, _, _) {
            final effectiveReceipt = checkout.lastReceipt ?? data.lastReceipt;
            final matchesStoredReceipt =
                effectiveReceipt != null &&
                data.lastReceipt?.id == effectiveReceipt.id;
            return home(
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
                outOfStockCount: data.outOfStockCount,
                activeProductCount: data.activeProductCount,
                activeCustomerCount: data.activeCustomerCount,
                lastReceipt: effectiveReceipt,
                lastReceiptBusinessDate: matchesStoredReceipt
                    ? data.lastReceiptBusinessDate
                    : null,
                lastReceiptRecordedAt: matchesStoredReceipt
                    ? data.lastReceiptRecordedAt
                    : null,
                lastReceiptMethod: matchesStoredReceipt
                    ? data.lastReceiptMethod
                    : null,
              ),
              refreshFailed: refreshFailed,
            );
          },
        );
      },
    );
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
    final ws = _workspace;
    return PopScope(
      canPop: _activeTab == AppTab.dashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _activeTab != AppTab.dashboard && mounted) {
          setState(() => _activeTab = AppTab.dashboard);
          _refresh();
        }
      },
      child: IndexedStack(
        index: _activeTabIndex,
        children: [
          _buildDashboardTab(context),
          _productsMounted && ws != null
              ? ProductsPage(
                  ws,
                  scanner: widget.scanner,
                  showBackButton: false,
                  refreshTick: _productsTick,
                )
              : const SizedBox.shrink(),
          _customersMounted && ws != null
              ? CustomersPage(
                  ws,
                  checkout: checkout,
                  scanner: widget.scanner,
                  showBackButton: false,
                  refreshTick: _customersTick,
                )
              : const SizedBox.shrink(),
          _moreMounted ? _buildMoreTab(context) : const SizedBox.shrink(),
        ],
      ),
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

    return InkWell(
      key: const ValueKey('drawer-subscription-badge'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(20),
              border: borderColor != null
                  ? Border.all(color: borderColor)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.captionStyle.copyWith(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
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
              ? Theme.of(context).colorScheme.onError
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
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
      if (mounted) _refresh();
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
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
                      style: context.captionStyle,
                    ),
                    if (workspace != null && _entitlement != null)
                      _buildSubscriptionBadge(
                        context,
                        _entitlement!,
                        onTap: () => openRoute(
                          SubscriptionPlanPage(workspace, gateway: _gateway),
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
          key: const ValueKey('shortcut-expenses'),
          leading: Icon(
            Icons.receipt_long_outlined,
            color: workspace == null ? c.textMuted : c.primary,
          ),
          title: Text(
            t('Expenses', 'Gastos'),
            style: context.strongStyle.copyWith(
              fontSize: 16,
              color: workspace == null ? c.textMuted : c.textPrimary,
            ),
          ),
          trailing: workspace == null
              ? Text(
                  t('Preview', 'Preview'),
                  style: context.captionStyle.copyWith(color: c.textMuted),
                )
              : null,
          onTap: workspace == null
              ? () => _showComingSoon(
                  context,
                  'Expense recording is unavailable in browser preview.',
                  'Walang lokal na database sa browser preview.',
                )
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
              t('Cash Drawer', 'Cash sa kaha'),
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
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.badgeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_outline, size: 12, color: c.badgeFg),
                        const SizedBox(width: 4),
                        Text(
                          t('Premium', 'Premium'),
                          style: context.captionStyle.copyWith(
                            color: c.badgeFg,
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
              await Navigator.push<bool>(
                context,
                MaterialPageRoute<bool>(
                  builder: (_) => SettingsPage(
                    workspace,
                    gateway: _gateway,
                    biometric: widget.biometric,
                    onLockNow: () {
                      if (!mounted) return;
                      Navigator.of(context).popUntil((r) => r.isFirst);
                      setState(() {
                        _activeTab = AppTab.dashboard;
                        _locked = true;
                      });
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
        ListTile(
          key: const ValueKey('shortcut-daily-guide'),
          leading: Icon(Icons.help_outline_rounded, color: c.primary),
          title: Text(
            t('How daily totals work', 'Gabay sa mga numero'),
            style: context.strongStyle.copyWith(fontSize: 16),
          ),
          onTap: () => _showDailyTotalsGuide(context),
        ),
      ],
    );
  }

  String? _formatLatestSaleTime(Language t, DailySummary summary) {
    final recordedAt = summary.lastReceiptRecordedAt;
    if (recordedAt == null) return null;
    final manila = DateTime.fromMillisecondsSinceEpoch(
      recordedAt,
      isUtc: true,
    ).add(const Duration(hours: 8));
    final hour12 = manila.hour % 12 == 0 ? 12 : manila.hour % 12;
    final minute = manila.minute.toString().padLeft(2, '0');
    final period = manila.hour < 12 ? 'AM' : 'PM';
    final timeStr = '$hour12:$minute $period';
    final saleDate = summary.lastReceiptBusinessDate;
    if (saleDate != null &&
        summary.businessDate.isNotEmpty &&
        saleDate != summary.businessDate) {
      final parsed = DateTime.tryParse(saleDate);
      if (parsed != null) {
        final months = t(
          'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec',
          'Ene Peb Mar Abr May Hun Hul Ago Set Okt Nob Dis',
        ).split(' ');
        return '${months[parsed.month - 1]} ${parsed.day} · $timeStr';
      }
    }
    return timeStr;
  }

  String? _formatLatestSaleDetails(
    Language t,
    DailySummary summary,
    SavedReceipt receipt,
  ) {
    final method = summary.lastReceiptMethod;
    if (method == 'cash') {
      if (receipt.change == 0 && receipt.received == receipt.total) {
        return t(
          'Cash · Exact ${pesos(receipt.received)}',
          'Cash · Eksakto ${pesos(receipt.received)}',
        );
      }
      return t(
        'Cash · Paid ${pesos(receipt.received)} · Change ${pesos(receipt.change)}',
        'Cash · Bayad ${pesos(receipt.received)} · Sukli ${pesos(receipt.change)}',
      );
    }
    if (method == 'cash+utang') {
      return t(
        'Cash + Utang · Paid ${pesos(receipt.received)}',
        'Cash + Utang · Bayad ${pesos(receipt.received)}',
      );
    }
    if (method == 'gcash') return 'GCash';
    if (method == 'gcash+utang') return 'GCash + Utang';
    if (method == 'maya') return 'Maya';
    if (method == 'maya+utang') return 'Maya + Utang';
    if (method == 'utang') return 'Utang';
    if (receipt.received > 0) {
      return t(
        'Paid ${pesos(receipt.received)} · Change ${pesos(receipt.change)}',
        'Bayad ${pesos(receipt.received)} · Sukli ${pesos(receipt.change)}',
      );
    }
    return null;
  }

  Widget home(
    BuildContext context,
    DailySummary summary, {
    bool refreshFailed = false,
  }) {
    final t = Language.of(context);
    final c = context.colors;
    final workspace = _workspace;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final sectionTitleStyle = context.strongStyle.copyWith(fontSize: 15);
    final isPremium = _entitlement?.isPremium ?? true;
    final inGrace =
        workspace != null &&
        (_entitlement?.status == PlanStatus.trialGrace ||
            _entitlement?.status == PlanStatus.paidGrace);

    Future<void> open(Widget page) async {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
      if (mounted) _refresh();
    }

    final profitIsLoss = summary.operatingProfit < 0;
    final profitNotes = <String>[
      if (summary.hasMissingCosts)
        t(
          '${pesos(summary.unknownCostSales)} missing cost',
          '${pesos(summary.unknownCostSales)} walang puhunan',
        ),
      if (summary.inventoryLosses > 0)
        t(
          'Includes ${pesos(summary.inventoryLosses)} stock loss',
          'May ${pesos(summary.inventoryLosses)} lugi sa stock',
        ),
    ];

    final showMorningPrompt =
        workspace != null &&
        summary.saleCount == 0 &&
        summary.expensesTotal == 0 &&
        summary.cashMovement == 0 &&
        !summary.hasOpeningCash &&
        !_dismissedMorningPrompt;

    final latestReceipt = summary.lastReceipt;
    final latestTime = latestReceipt != null
        ? _formatLatestSaleTime(t, summary)
        : null;
    final latestDetails = latestReceipt != null
        ? _formatLatestSaleDetails(t, summary, latestReceipt)
        : null;

    return DemoPage(
      header: _buildDashboardHeader(context, t, summary.businessDate),
      activeTab: AppTab.dashboard,
      trailing: _buildConnectivityButton(context, t),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 620;
          final stackKpis = textScale >= 1.35 && constraints.maxWidth < 360;

          final profitCard = _MetricCard(
            key: const ValueKey('kpi-net-profit'),
            label: t('Net profit', 'Malinis na tubo'),
            value: pesos(summary.operatingProfit),
            valueColor: profitIsLoss ? c.danger : null,
            icon: profitIsLoss
                ? Icons.trending_down_rounded
                : Icons.trending_up_rounded,
            iconColor: profitIsLoss ? c.danger : c.primary,
            iconBg: profitIsLoss ? c.dangerSoft : c.primarySoft,
            subtitle: profitNotes.isEmpty ? null : profitNotes.join(' · '),
            subtitleColor: summary.hasMissingCosts ? c.warning : null,
            compact: compact,
            semanticHint: workspace == null
                ? null
                : t('Opens Profit and Loss report', 'Buksan ang ulat ng tubo'),
            onTap: workspace == null
                ? null
                : () => open(
                    ReportsPage(
                      workspace,
                      initialSection: ReportSection.profitLoss,
                    ),
                  ),
          );

          final expensesCard = _MetricCard(
            key: const ValueKey('kpi-expenses'),
            label: t('Expenses', 'Gastos'),
            value: pesos(summary.expensesTotal),
            icon: Icons.receipt_long_outlined,
            iconColor: c.info,
            iconBg: c.infoSoft,
            compact: compact,
            semanticHint: workspace == null
                ? null
                : t('Opens Expenses', 'Buksan ang Gastos'),
            onTap: workspace == null
                ? null
                : () => open(ExpensesPage(workspace)),
          );

          final cashCard = _MetricCard(
            key: const ValueKey('kpi-cash'),
            label: summary.hasOpeningCash
                ? t('Drawer cash', 'Cash sa kaha')
                : t('Cash flow', 'Galaw ng cash'),
            value: summary.hasOpeningCash
                ? pesos(summary.expectedCash!)
                : signedPesos(summary.cashMovement),
            icon: Icons.account_balance_wallet_outlined,
            iconColor: c.primary,
            iconBg: c.primarySoft,
            subtitle: summary.hasOpeningCash
                ? null
                : t('No opening cash', 'Walang panukli'),
            subtitleColor: summary.hasOpeningCash
                ? null
                : (showMorningPrompt ? c.textMuted : c.primaryStrong),
            compact: compact,
            semanticHint: workspace == null
                ? null
                : t('Opens Cash Drawer', 'Buksan ang Cash sa kaha'),
            onTap: workspace == null
                ? null
                : () => open(CashDrawerPage(workspace)),
          );

          final utangCard = _MetricCard(
            key: const ValueKey('kpi-utang'),
            label: t('Utang', 'Utang'),
            value: pesos(summary.outstandingUtang),
            icon: Icons.assignment_outlined,
            iconColor: c.warning,
            iconBg: c.warningSoft,
            compact: compact,
            semanticHint: workspace == null
                ? null
                : t('Opens all Suki accounts', 'Buksan ang lahat ng Suki'),
            onTap: workspace == null
                ? null
                : () => open(
                    CustomersPage(
                      workspace,
                      checkout: checkout,
                      scanner: widget.scanner,
                      initialFilter: CustomerBalanceFilter.all,
                    ),
                  ),
          );

          final heroCard = MergeSemantics(
            child: Semantics(
              button: workspace != null,
              hint: workspace == null
                  ? null
                  : (isPremium
                        ? t('Opens Analytics', 'Buksan ang Analytics')
                        : t('Opens Reports', 'Buksan ang Mga Ulat')),
              child: Container(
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
                        : () => open(
                            isPremium
                                ? AnalyticsPage(workspace, gateway: _gateway)
                                : ReportsPage(workspace),
                          ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -12,
                          bottom: -4,
                          child: ExcludeSemantics(
                            child: IgnorePointer(
                              child: Opacity(
                                opacity: context.isDarkMode ? 0.56 : 0.48,
                                child: SizedBox(
                                  width: compact ? 148 : 168,
                                  height: compact ? 80 : 92,
                                  child: const FittedBox(
                                    fit: BoxFit.contain,
                                    alignment: Alignment.bottomRight,
                                    child: SizedBox(
                                      width: 320,
                                      height: 170,
                                      child: SariStorefrontArtwork(
                                        watermark: true,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: ExcludeSemantics(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    stops: const [0.0, 0.54, 1.0],
                                    colors: [
                                      c.heroBg.withValues(alpha: 0.90),
                                      c.heroBg.withValues(alpha: 0.42),
                                      c.heroBg.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: compact
                              ? const EdgeInsets.fromLTRB(14, 10, 14, 10)
                              : const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t("Today's sales", 'Benta ngayong araw'),
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: c.heroSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              MoneyText(
                                pesos(summary.salesTotal),
                                style: context.displayStyle.copyWith(
                                  color: c.onHero,
                                  fontSize: compact ? 28 : 32,
                                ),
                              ),
                              SizedBox(height: compact ? 4 : 8),
                              Wrap(
                                spacing: compact ? 6 : 8,
                                runSpacing: 5,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    t(
                                      '${summary.saleCount} ${summary.saleCount == 1 ? 'sale' : 'sales'}',
                                      '${summary.saleCount} benta',
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: c.heroSecondary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  if (workspace != null)
                                    Container(
                                      key: const ValueKey(
                                        'dashboard-analytics-cue',
                                      ),
                                      decoration: BoxDecoration(
                                        color: c.heroChipBg,
                                        borderRadius: controlCorners,
                                        border: Border.all(
                                          color: c.onHero.withValues(
                                            alpha: 0.20,
                                          ),
                                        ),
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
                                              isPremium
                                                  ? 'Analytics'
                                                  : t('Reports', 'Mga Ulat'),
                                              style: context.captionStyle
                                                  .copyWith(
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
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          final Widget? morningPromptWidget = showMorningPrompt
              ? Container(
                  key: const ValueKey('dashboard-morning-prompt'),
                  padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: controlCorners,
                    border: Border.all(
                      color: c.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.wb_sunny_outlined,
                        color: c.primaryStrong,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t(
                            'Start of day: set opening cash',
                            'Simula ng araw: itakda ang panukli',
                          ),
                          style: context.captionStyle.copyWith(
                            color: c.primaryStrong,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        key: const ValueKey('morning-set-opening-cash'),
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onPressed: () => open(CashDrawerPage(workspace)),
                        child: Text(t('Set', 'Itakda')),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: const ValueKey('dismiss-morning-prompt'),
                        tooltip: t('Dismiss', 'Isara'),
                        onPressed: () =>
                            setState(() => _dismissedMorningPrompt = true),
                        icon: Icon(
                          Icons.close,
                          size: 18,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : null;

          final kpiWidgets = <Widget>[
            if (stackKpis) ...[
              profitCard,
              const SizedBox(height: 10),
              expensesCard,
              const SizedBox(height: 10),
              cashCard,
              const SizedBox(height: 10),
              utangCard,
            ] else ...[
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: profitCard),
                    const SizedBox(width: 10),
                    Expanded(child: expensesCard),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cashCard),
                    const SizedBox(width: 10),
                    Expanded(child: utangCard),
                  ],
                ),
              ),
            ],
          ];

          final secondaryWidgets = <Widget>[
            if (workspace != null) ...[
              Text(
                t('Quick actions', 'Mga mabilisang gawain'),
                style: sectionTitleStyle,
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
                        iconColor: c.warning,
                        iconBg: c.warningSoft,
                        compact: compact,
                        onTap: () => open(
                          CustomersPage(
                            workspace,
                            checkout: checkout,
                            scanner: widget.scanner,
                            initialFilter: CustomerBalanceFilter.withBalance,
                          ),
                        ),
                      ),
                    ),
                    gap,
                    Expanded(
                      child: SariActionTile(
                        key: const ValueKey('quick-expense'),
                        label: t('Add expense', 'Mag-gastos'),
                        icon: Icons.post_add_rounded,
                        iconColor: c.info,
                        iconBg: c.infoSoft,
                        compact: compact,
                        onTap: () => open(
                          ExpensesPage(workspace, autoFocusAmount: true),
                        ),
                      ),
                    ),
                    gap,
                    Expanded(
                      child: SariActionTile(
                        key: const ValueKey('quick-receive'),
                        label: t('Receive stock', 'Tanggap stock'),
                        icon: Icons.inventory_2_outlined,
                        iconColor: c.primaryStrong,
                        iconBg: c.primarySoft,
                        compact: compact,
                        onTap: () => open(ReceiveStockPage(workspace)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (summary.inventoryAttentionCount > 0 && workspace != null) ...[
              const SizedBox(height: 12),
              () {
                final hasOut = summary.outOfStockCount > 0;
                final alertBg = hasOut ? c.dangerSoft : c.warningSoft;
                final alertFg = hasOut ? c.danger : c.warning;
                final alertIcon = hasOut
                    ? Icons.error_outline_rounded
                    : Icons.warning_amber_rounded;
                final String alertText;
                if (hasOut && summary.lowStockCount > 0) {
                  alertText = t(
                    '${summary.outOfStockCount} out of stock · ${summary.lowStockCount} low stock',
                    '${summary.outOfStockCount} ubos na stock · ${summary.lowStockCount} mababa ang stock',
                  );
                } else if (hasOut) {
                  alertText = t(
                    '${summary.outOfStockCount} out-of-stock ${summary.outOfStockCount == 1 ? 'item' : 'items'}',
                    '${summary.outOfStockCount} panindang ubos na ang stock',
                  );
                } else {
                  alertText = t(
                    '${summary.lowStockCount} low-stock ${summary.lowStockCount == 1 ? 'item' : 'items'}',
                    '${summary.lowStockCount} panindang mababa ang stock',
                  );
                }
                return MergeSemantics(
                  child: Semantics(
                    button: true,
                    hint: t('Opens Inventory alerts', 'Buksan ang Imbentaryo'),
                    child: Material(
                      color: alertBg,
                      shape: RoundedRectangleBorder(
                        borderRadius: corners,
                        side: BorderSide(
                          color: alertFg.withValues(alpha: 0.32),
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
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
                              Icon(alertIcon, color: alertFg),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  alertText,
                                  style: TextStyle(
                                    color: alertFg,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right, color: alertFg),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }(),
            ],
            if (summary.hasDigitalReceipts) ...[
              const SizedBox(height: 12),
              MergeSemantics(
                child: Semantics(
                  button: workspace != null,
                  hint: workspace == null
                      ? null
                      : t(
                          'Opens Payment Breakdown report',
                          'Buksan ang ulat ng bayad',
                        ),
                  child: Material(
                    key: const ValueKey('digital-receipts-card'),
                    color: c.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: corners,
                      side: BorderSide(color: c.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: workspace == null
                          ? null
                          : () => open(
                              ReportsPage(
                                workspace,
                                initialSection: ReportSection.payments,
                              ),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    t('Digital receipts', 'Bayad sa e-wallet'),
                                    style: sectionTitleStyle,
                                  ),
                                ),
                                if (workspace != null)
                                  Icon(
                                    Icons.chevron_right,
                                    size: 18,
                                    color: c.textMuted,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'GCash',
                                        style: context.captionStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      MoneyText(
                                        pesos(summary.gcashTotal),
                                        style: context.kpiAmountStyle.copyWith(
                                          fontSize: 17,
                                          color: c.info,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Maya',
                                        style: context.captionStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      MoneyText(
                                        pesos(summary.mayaTotal),
                                        style: context.kpiAmountStyle.copyWith(
                                          fontSize: 17,
                                          color: c.primaryStrong,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              t(
                                'Totals only · no wallet balance',
                                'Kabuuan lang · walang wallet balance',
                              ),
                              style: context.captionStyle,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (latestReceipt != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('Latest sale', 'Huling benta'),
                      style: sectionTitleStyle,
                    ),
                  ),
                  if (workspace != null)
                    TextButton(
                      key: const ValueKey('latest-sale-view-history'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => open(HistoryPage(workspace)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t('History', 'Kasaysayan')),
                          const Icon(Icons.chevron_right, size: 16),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              MergeSemantics(
                child: Semantics(
                  button: workspace != null,
                  hint: workspace == null
                      ? null
                      : t('Opens Sale Details', 'Buksan ang detalye ng benta'),
                  child: Material(
                    color: c.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: corners,
                      side: BorderSide(color: c.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('latest-sale'),
                      onTap: workspace == null
                          ? null
                          : () => open(
                              SaleCorrectionPage(workspace, latestReceipt.id),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Text(
                                    t(
                                      'Sale #${latestReceipt.sequence}',
                                      'Benta #${latestReceipt.sequence}',
                                    ),
                                    style: context.strongStyle.copyWith(
                                      fontSize: 15.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                MoneyText(
                                  pesos(latestReceipt.total),
                                  style: context.strongStyle.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                if (workspace != null) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 16,
                                    color: c.textMuted,
                                  ),
                                ],
                              ],
                            ),
                            if (latestDetails != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                latestDetails,
                                style: context.captionStyle.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ] else if (workspace != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                t('View history', 'Kasaysayan'),
                                style: context.captionStyle,
                              ),
                            ],
                            if (latestTime != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                latestTime,
                                style: context.captionStyle.copyWith(
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ];

          final useTwoPane =
              constraints.maxWidth >= 560 && secondaryWidgets.isNotEmpty;
          return RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              children: [
                if (refreshFailed) ...[
                  Container(
                    key: const ValueKey('dashboard-refresh-error'),
                    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                    decoration: BoxDecoration(
                      color: c.dangerSoft,
                      borderRadius: controlCorners,
                      border: Border.all(
                        color: c.danger.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: c.danger,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(
                              'Could not refresh figures. Showing saved totals.',
                              'Hindi ma-refresh ang mga numero. Huling na-save ang ipinapakita.',
                            ),
                            style: context.captionStyle.copyWith(
                              color: c.danger,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        TextButton(
                          key: const ValueKey('dashboard-refresh-retry'),
                          style: TextButton.styleFrom(
                            foregroundColor: c.danger,
                            minimumSize: const Size(48, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          onPressed: _refresh,
                          child: Text(t('Retry', 'Ulitin')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (inGrace) ...[
                  Material(
                    color: c.warningSoft,
                    shape: RoundedRectangleBorder(
                      borderRadius: controlCorners,
                      side: BorderSide(
                        color: c.warning.withValues(alpha: 0.35),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: const ValueKey('dashboard-grace-banner'),
                      borderRadius: controlCorners,
                      onTap: () => open(
                        SubscriptionPlanPage(workspace, gateway: _gateway),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule_outlined,
                              color: c.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                () {
                                  final days = _entitlement!.graceRemainingDays(
                                    DateTime.now(),
                                  );
                                  return days == 1
                                      ? t(
                                          'Premium grace period · 1 day left',
                                          'Palugit ng Premium · 1 araw na lang',
                                        )
                                      : t(
                                          'Premium grace period · $days days left',
                                          'Palugit ng Premium · $days araw na lang',
                                        );
                                }(),
                                style: context.captionStyle.copyWith(
                                  color: c.warning,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right,
                              color: c.warning,
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (useTwoPane) ...[
                  if (morningPromptWidget != null) ...[
                    morningPromptWidget,
                    const SizedBox(height: 12),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            heroCard,
                            const SizedBox(height: 12),
                            ...kpiWidgets,
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 5,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: secondaryWidgets,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  heroCard,
                  if (morningPromptWidget != null) ...[
                    const SizedBox(height: 10),
                    morningPromptWidget,
                  ],
                  const SizedBox(height: 12),
                  ...kpiWidgets,
                  if (secondaryWidgets.isNotEmpty) ...[
                    SizedBox(height: compact ? 10 : 14),
                    ...secondaryWidgets,
                  ],
                ],
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.center,
                  child: TextButton.icon(
                    key: const ValueKey('dashboard-totals-guide'),
                    style: TextButton.styleFrom(
                      foregroundColor: c.textSecondary,
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onPressed: () => _showDailyTotalsGuide(context),
                    icon: const Icon(Icons.help_outline_rounded, size: 18),
                    label: Text(
                      t(
                        'How daily totals work',
                        'Paano kinukwenta ang mga numero?',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.compact,
    this.valueColor,
    this.subtitle,
    this.subtitleColor,
    this.semanticHint,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final bool compact;
  final Color? valueColor;
  final String? subtitle;
  final Color? subtitleColor;
  final String? semanticHint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        hint: semanticHint,
        child: Container(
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
                constraints: BoxConstraints(minHeight: compact ? 66 : 78),
                padding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: compact ? 7 : 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: innerCorners,
                          ),
                          child: Icon(icon, color: iconColor, size: 16),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.captionStyle.copyWith(
                              color: c.textSecondary,
                              fontSize: 13,
                              height: 1.15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 6 : 9),
                    MoneyText(
                      value,
                      style: context.kpiAmountStyle.copyWith(color: valueColor),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: context.captionStyle.copyWith(
                          color: subtitleColor,
                          height: 1.2,
                          fontWeight: subtitleColor != null
                              ? FontWeight.w600
                              : null,
                        ),
                      ),
                    ],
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
