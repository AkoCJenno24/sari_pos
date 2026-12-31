import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/barcode_scanner.dart';
import '../../catalog/application/store_workspace.dart';
import '../../checkout/application/checkout.dart';
import '../../checkout/domain/sale.dart';
import '../../checkout/presentation/selection.dart';
import '../../history/domain/phase3_extensions.dart';
import '../domain/customer.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage(
    this.workspace, {
    super.key,
    this.checkout,
    this.scanner = const OfflineBarcodeScanner(),
    this.initialFilter = CustomerBalanceFilter.all,
    this.showBackButton = true,
    this.refreshTick,
  });

  final StoreWorkspace workspace;
  final Checkout? checkout;
  final BarcodeScanner scanner;
  final CustomerBalanceFilter initialFilter;
  final bool showBackButton;
  final ValueListenable<int>? refreshTick;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();
  String _query = '';
  late CustomerBalanceFilter _filter = widget.initialFilter;
  late Future<List<CustomerAccount>> _customersFuture = _loadCustomers();
  List<CustomerAccount>? _cachedCustomers;

  Future<List<CustomerAccount>> _loadCustomers() async {
    final list = await widget.workspace.listCustomers(includeArchived: true);
    _cachedCustomers = list;
    return list;
  }

  @override
  void initState() {
    super.initState();
    widget.refreshTick?.addListener(_onExternalRefresh);
  }

  @override
  void didUpdateWidget(CustomersPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      oldWidget.refreshTick?.removeListener(_onExternalRefresh);
      widget.refreshTick?.addListener(_onExternalRefresh);
    }
  }

  void _onExternalRefresh() {
    if (mounted) _reload();
  }

  @override
  void dispose() {
    widget.refreshTick?.removeListener(_onExternalRefresh);
    _search.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _customersFuture = _loadCustomers();
    });
  }

  Future<void> _showArchivedSheet(List<CustomerAccount> archived) async {
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                t('Archived Customers', 'Mga naka-archive na suki'),
                style: context.strongStyle.copyWith(fontSize: 17),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: archived.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final c = archived[i];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: corners,
                        border: Border.all(color: context.colors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(c.nickname, style: context.strongStyle),
                          ),
                          FilledButton.tonal(
                            key: ValueKey('restore-customer-${c.nickname}'),
                            onPressed: () async {
                              await widget.workspace.restoreCustomer(c.id);
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              if (!mounted) return;
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    t(
                                      'Restored ${c.nickname}.',
                                      'Naibalik si ${c.nickname}.',
                                    ),
                                  ),
                                ),
                              );
                              _reload();
                            },
                            child: Text(t('Restore', 'Ibalik')),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Suki & Utang', 'Mga Suki'),
      activeTab: AppTab.customers,
      back: widget.showBackButton ? () => Navigator.maybePop(context) : null,
      trailing: IconButton(
        key: const ValueKey('add-customer-button'),
        tooltip: t('Add Customer', 'Magdagdag ng suki'),
        onPressed: () async {
          final added = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(
              builder: (_) => AddCustomerPage(widget.workspace),
            ),
          );
          if (added == true && mounted) _reload();
        },
        icon: Icon(
          Icons.person_add_outlined,
          color: context.colors.primary,
          size: 25,
        ),
      ),
      child: FutureBuilder<List<CustomerAccount>>(
        future: _customersFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError && _cachedCustomers == null) {
            return SariEmptyState(
              icon: Icons.error_outline_rounded,
              title: t('Cannot load customers', 'Hindi mabuksan ang mga suki'),
              subtitle: t(
                'Check device storage and retry.',
                'Tingnan ang espasyo at subukang muli.',
              ),
              actionLabel: t('Retry', 'Subukang muli'),
              onAction: _reload,
            );
          }
          if (snapshot.connectionState != ConnectionState.done &&
              _cachedCustomers == null) {
            return const SariLoadingView();
          }
          final allCustomers = snapshot.data ?? _cachedCustomers ?? const [];
          final customers = [
            for (final c in allCustomers)
              if (c.archivedAt == null) c,
          ];
          final archived = [
            for (final c in allCustomers)
              if (c.archivedAt != null) c,
          ];
          final outstanding = totalOutstandingUtang(customers);
          final withBalanceCount = customers.where((c) => c.hasBalance).length;
          final settledCount = customers.length - withBalanceCount;
          final visible = filterCustomers(
            customers,
            query: _query,
            filter: _filter,
          );
          final hasActiveFilters =
              _query.trim().isNotEmpty || _filter != CustomerBalanceFilter.all;
          final c = context.colors;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('customers-outstanding-summary'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: outstanding > 0 ? c.warningSoft : c.primarySoft,
                  borderRadius: corners,
                  border: Border.all(
                    color: (outstanding > 0 ? c.warning : c.primary).withValues(
                      alpha: 0.25,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t('Outstanding utang', 'Kabuuang utang'),
                            style: TextStyle(
                              color: c.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          MoneyText(
                            pesos(outstanding),
                            key: const ValueKey('customers-outstanding-total'),
                            style: context.amountStyle.copyWith(
                              fontSize: 22,
                              color: outstanding > 0
                                  ? c.warning
                                  : c.primaryStrong,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          customers.isEmpty
                              ? t('No active suki', 'Wala pang suki')
                              : t(
                                  '$withBalanceCount of ${customers.length} owe',
                                  '$withBalanceCount sa ${customers.length} may utang',
                                ),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (archived.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          TextButton.icon(
                            key: const ValueKey('show-archived-customers'),
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                            ),
                            onPressed: () => _showArchivedSheet(archived),
                            icon: const Icon(Icons.archive_outlined, size: 15),
                            label: Text(
                              t(
                                'Archived (${archived.length})',
                                'Naka-archive (${archived.length})',
                              ),
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (customers.isNotEmpty) ...[
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('customers-search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: t(
                      'Search suki or mobile...',
                      'Hanapin ang suki...',
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            key: const ValueKey('customers-search-clear'),
                            tooltip: t('Clear search', 'Burahin ang hanap'),
                            onPressed: () {
                              _search.clear();
                              FocusScope.of(context).unfocus();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close, size: 18),
                          ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _CustomerFilterButton(
                        key: const ValueKey('customers-filter-all'),
                        label: '${t("All", "Lahat")} (${customers.length})',
                        selected: _filter == CustomerBalanceFilter.all,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          setState(() => _filter = CustomerBalanceFilter.all);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _CustomerFilterButton(
                        key: const ValueKey('customers-filter-with-balance'),
                        label:
                            '${t("With balance", "May utang")} ($withBalanceCount)',
                        selected: _filter == CustomerBalanceFilter.withBalance,
                        warningAccent: withBalanceCount > 0,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          setState(
                            () => _filter = CustomerBalanceFilter.withBalance,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _CustomerFilterButton(
                        key: const ValueKey('customers-filter-settled'),
                        label: '${t("Settled", "Bayad")} ($settledCount)',
                        selected: _filter == CustomerBalanceFilter.settled,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          setState(
                            () => _filter = CustomerBalanceFilter.settled,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: visible.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          child: SariEmptyState(
                            icon: hasActiveFilters
                                ? Icons.search_off_rounded
                                : Icons.people_outline_rounded,
                            title: hasActiveFilters
                                ? t(
                                    'No matching customers.',
                                    'Walang tugmang suki.',
                                  )
                                : t(
                                    'No customers yet. Add a suki using just a nickname.',
                                    'Wala pang suki. Magdagdag gamit ang palayaw lang.',
                                  ),
                            subtitle: hasActiveFilters
                                ? t(
                                    'Try another keyword or clear your balance filter.',
                                    'Subukan ang ibang salita o i-clear ang filter.',
                                  )
                                : t(
                                    'Track utang balances and repayments offline.',
                                    'Subaybayan ang utang at bayad kahit offline.',
                                  ),
                            actionLabel: hasActiveFilters
                                ? t('Clear filters', 'I-clear ang filter')
                                : t('Add Customer', 'Magdagdag ng suki'),
                            onAction: hasActiveFilters
                                ? () {
                                    _search.clear();
                                    FocusScope.of(context).unfocus();
                                    setState(() {
                                      _query = '';
                                      _filter = CustomerBalanceFilter.all;
                                    });
                                  }
                                : () async {
                                    final added = await Navigator.push<bool>(
                                      context,
                                      MaterialPageRoute<bool>(
                                        builder: (_) =>
                                            AddCustomerPage(widget.workspace),
                                      ),
                                    );
                                    if (added == true && mounted) _reload();
                                  },
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          final next = _loadCustomers();
                          setState(() {
                            _customersFuture = next;
                          });
                          await next.then<void>((_) {}).catchError((_) {});
                        },
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(top: 2, bottom: 16),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final customer = visible[index];
                            final colors = context.colors;
                            final hasDebt = customer.hasBalance;
                            final availCredit = customer.availableCredit;
                            return MergeSemantics(
                              child: Semantics(
                                button: true,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: corners,
                                    boxShadow: context.cardShadow,
                                  ),
                                  child: Material(
                                    color: colors.surface,
                                    borderRadius: corners,
                                    child: InkWell(
                                      key: ValueKey(
                                        'customer-card-${customer.nickname}',
                                      ),
                                      borderRadius: corners,
                                      onTap: () async {
                                        await Navigator.push<void>(
                                          context,
                                          MaterialPageRoute<void>(
                                            builder: (_) => CustomerDetailPage(
                                              widget.workspace,
                                              customer,
                                              checkout: widget.checkout,
                                              scanner: widget.scanner,
                                            ),
                                          ),
                                        );
                                        if (mounted) _reload();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: corners,
                                          border: Border.all(
                                            color: customer.isOverLimit
                                                ? colors.danger.withValues(
                                                    alpha: 0.5,
                                                  )
                                                : colors.border,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              backgroundColor:
                                                  customer.isOverLimit
                                                  ? colors.dangerSoft
                                                  : (hasDebt
                                                        ? colors.warningSoft
                                                        : colors.primarySoft),
                                              child: Icon(
                                                Icons.person_outline,
                                                color: customer.isOverLimit
                                                    ? colors.danger
                                                    : (hasDebt
                                                          ? colors.warning
                                                          : colors.primary),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    customer.nickname,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: context.strongStyle
                                                        .copyWith(
                                                          fontSize: 15.5,
                                                        ),
                                                  ),
                                                  if (customer.creditLimit !=
                                                      null) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      customer.isOverLimit
                                                          ? '${t("Over limit by", "Lampas nang")} ${pesos(customer.overLimitBy)}'
                                                          : '${t("Limit", "Limit")} ${pesos(customer.creditLimit!)} · ${t("Avail", "Natitira")} ${pesos(availCredit!)}',
                                                      style: TextStyle(
                                                        color:
                                                            customer.isOverLimit
                                                            ? colors.danger
                                                            : colors
                                                                  .textSecondary,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            customer.isOverLimit
                                                            ? FontWeight.w700
                                                            : FontWeight.normal,
                                                      ),
                                                    ),
                                                  ],
                                                  if (customer.mobile !=
                                                      null) ...[
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      customer.mobile!,
                                                      style: TextStyle(
                                                        color: colors.textMuted,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                MoneyText(
                                                  pesos(customer.balance),
                                                  style: TextStyle(
                                                    color: customer.isOverLimit
                                                        ? colors.danger
                                                        : (hasDebt
                                                              ? colors.warning
                                                              : colors
                                                                    .primaryStrong),
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w800,
                                                    fontFeatures: const [
                                                      FontFeature.tabularFigures(),
                                                    ],
                                                  ),
                                                ),
                                                Text(
                                                  hasDebt
                                                      ? t('Owed', 'Utang')
                                                      : t('Settled', 'Bayad'),
                                                  style: TextStyle(
                                                    color: colors.textMuted,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              Icons.chevron_right,
                                              size: 18,
                                              color: colors.textMuted,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CustomerFilterButton extends StatelessWidget {
  const _CustomerFilterButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.warningAccent = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool warningAccent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = selected ? c.primary : c.surface;
    final fg = selected
        ? c.onPrimary
        : (warningAccent ? c.warning : c.textPrimary);
    final borderColor = selected
        ? c.primary
        : (warningAccent ? c.warning.withValues(alpha: 0.4) : c.border);

    return Material(
      color: bg,
      borderRadius: controlCorners,
      child: InkWell(
        borderRadius: controlCorners,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: controlCorners,
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: fg,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AddCustomerPage extends StatefulWidget {
  const AddCustomerPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

  @override
  State<AddCustomerPage> createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final _nickname = TextEditingController();
  final _mobile = TextEditingController();
  final _address = TextEditingController();
  final _notes = TextEditingController();
  final _limit = TextEditingController();

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nickname.dispose();
    _mobile.dispose();
    _address.dispose();
    _notes.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final t = Language.of(context);
    final result = validateCustomerInput(
      nickname: _nickname.text,
      mobile: _mobile.text,
      address: _address.text,
      notes: _notes.text,
      creditLimitText: _limit.text,
    );
    if (result.error != null) {
      setState(() {
        _error = switch (result.error!) {
          CustomerValidationError.blankNickname => t(
            'Enter a customer nickname.',
            'Ilagay ang palayaw ng suki.',
          ),
          CustomerValidationError.invalidCreditLimit => t(
            'Enter a valid credit limit (₱0.00 or more) or leave blank.',
            'Maglagay ng tamang credit limit o iwanang blangko.',
          ),
        };
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.addCustomer(result.value!);
      if (mounted) Navigator.pop(context, true);
    } on CustomerConflict {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t(
          'A customer with that nickname already exists.',
          'May suki nang kapareho ng palayaw na ito.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = t(
          'Could not save customer. Check storage and retry.',
          'Hindi na-save ang suki. Subukang muli.',
        );
      });
    }
  }

  bool get _hasUnsavedInput =>
      _nickname.text.trim().isNotEmpty ||
      _mobile.text.trim().isNotEmpty ||
      _address.text.trim().isNotEmpty ||
      _notes.text.trim().isNotEmpty ||
      _limit.text.trim().isNotEmpty;

  Future<void> _confirmExit() async {
    if (_saving) return;
    if (!_hasUnsavedInput) {
      Navigator.pop(context);
      return;
    }
    final t = Language.of(context);
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Discard new customer?', 'Itapon ang bagong suki?')),
        content: Text(
          t(
            'The customer details you entered have not been saved.',
            'Hindi pa naka-save ang mga detalye ng suki na inilagay mo.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Keep editing', 'Ituloy')),
          ),
          FilledButton(
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Discard', 'Itapon')),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return PopScope(
      canPop: !_saving && !_hasUnsavedInput,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: DemoPage(
        title: t('Add Customer', 'Magdagdag ng suki'),
        activeTab: AppTab.customers,
        showBottomNav: false,
        back: _saving ? null : _confirmExit,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.only(top: 4, bottom: 16),
                children: [
                  Text(
                    t(
                      'Only a nickname is required. All other details are optional.',
                      'Palayaw lang ang kailangan. Opsyonal ang iba pang detalye.',
                    ),
                    style: TextStyle(
                      color: context.colors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('customer-nickname'),
                    controller: _nickname,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Nickname', 'Palayaw'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('customer-mobile'),
                    controller: _mobile,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Mobile (optional)', 'Numero (opsyonal)'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('customer-address'),
                    controller: _address,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Address (optional)', 'Tirahan (opsyonal)'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('customer-limit'),
                    controller: _limit,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t(
                        'Credit limit (₱, optional)',
                        'Limit ng utang (₱, opsyonal)',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('customer-notes'),
                    controller: _notes,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: context.colors.dangerSoft,
                        borderRadius: controlCorners,
                      ),
                      child: Text(
                        _error!,
                        style: TextStyle(
                          color: context.colors.danger,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    gap,
                  ],
                  SafeArea(
                    top: false,
                    child: FilledButton(
                      key: const ValueKey('save-customer'),
                      onPressed: _saving ? null : _save,
                      child: Text(t('Save Customer', 'I-save ang suki')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomerDetailPage extends StatefulWidget {
  const CustomerDetailPage(
    this.workspace,
    this.initialCustomer, {
    super.key,
    this.checkout,
    this.scanner = const OfflineBarcodeScanner(),
  });

  final StoreWorkspace workspace;
  final CustomerAccount initialCustomer;
  final Checkout? checkout;
  final BarcodeScanner scanner;

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  late CustomerAccount _customer = widget.initialCustomer;
  late Future<List<DebtActivityRecord>> _activityFuture = widget.workspace
      .listCustomerActivity(widget.initialCustomer.id);
  late Future<List<DigitalRefundRecord>> _refundsFuture = widget.workspace
      .listDigitalRefunds(customerId: widget.initialCustomer.id);

  ManualDebtEntryType? _entryType;
  DebtCorrectionReason? _correctionReason;
  bool _reduceDebt = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final all = await widget.workspace.listCustomers(includeArchived: true);
    final updated = all.where((c) => c.id == _customer.id).firstOrNull;
    if (!mounted) return;
    setState(() {
      if (updated != null) _customer = updated;
      _activityFuture = widget.workspace.listCustomerActivity(_customer.id);
      _refundsFuture = widget.workspace.listDigitalRefunds(
        customerId: _customer.id,
      );
    });
  }

  Future<void> _deleteOrArchiveCustomer() async {
    if (_saving) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          t('Delete or archive customer?', 'Burahin o i-archive ang suki?'),
        ),
        content: Text(
          t(
            'Unused customers are deleted permanently. Customers with transaction history are archived once their utang balance is zero.',
            'Permanenteng buburahin ang suking walang transaksyon. Ia-archive naman ang may history kapag zero na ang utang.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-delete-or-archive-customer'),
            style: dialogDangerButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Continue', 'Ituloy')),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await widget.workspace.deleteCustomer(_customer.id);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Deleted ${_customer.nickname}.',
              'Nabura si ${_customer.nickname}.',
            ),
          ),
        ),
      );
      Navigator.pop(context);
    } on ArchiveConflict catch (e) {
      if (e == ArchiveConflict.inUseCannotDelete) {
        try {
          await widget.workspace.archiveCustomer(_customer.id);
          if (!mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Archived ${_customer.nickname}.',
                  'Naka-archive na si ${_customer.nickname}.',
                ),
              ),
            ),
          );
          Navigator.pop(context);
        } on ArchiveConflict {
          if (!mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Settle remaining utang balance before archiving.',
                  'Bayaran muna ang natitirang utang bago mag-archive.',
                ),
              ),
            ),
          );
        }
      } else {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              t(
                'Settle remaining utang balance before deleting or archiving.',
                'Bayaran muna ang natitirang utang bago burahin o i-archive.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _settleDigitalRefund(DigitalRefundRecord refund) async {
    if (_saving) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await widget.workspace.settleDigitalRefund(
        DigitalRefundSettlementInput(
          refundOperationId: refund.refundOperationId,
        ),
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Marked ${pesos(refund.amountDue)} ${refund.method.toUpperCase()} refund settled.',
              'Naitalang naibalik ang ${pesos(refund.amountDue)} ${refund.method.toUpperCase()} sukli.',
            ),
          ),
        ),
      );
      await _reload();
    } on RefundConflict {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'This digital refund was already settled.',
              'Naitala nang naibalik ang sukling ito.',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _reasonLabel(Language t, DebtCorrectionReason reason) =>
      switch (reason) {
        DebtCorrectionReason.notebookOverstatement => t(
          'Notebook overstatement',
          'Sobra sa notebook',
        ),
        DebtCorrectionReason.notebookUnderstatement => t(
          'Notebook understatement',
          'Kulang sa notebook',
        ),
        DebtCorrectionReason.entryError => t('Entry error', 'Maling nailagay'),
      };

  String _formatMethodLabel(String? method) => switch (method) {
    'gcash' => 'GCash',
    'maya' => 'Maya',
    _ => 'Cash',
  };

  String _activityTitle(Language t, DebtActivityRecord record) =>
      switch (record.kind) {
        'opening_balance' => t('Opening balance', 'Panimulang utang'),
        'sale' => t('Merchandise sale', 'Benta sa utang'),
        'repayment' => t(
          'Repayment · ${_formatMethodLabel(record.paymentMethod)}',
          'Bayad · ${_formatMethodLabel(record.paymentMethod)}',
        ),
        'repayment_reversal' => t('Repayment reversal', 'Binalik na bayad'),
        'balance_correction' =>
          record.reasonCode != null
              ? _reasonLabel(
                  t,
                  DebtCorrectionReason.fromCode(record.reasonCode!),
                )
              : t('Balance correction', 'Pagtatama ng utang'),
        _ => record.kind,
      };

  String _reversalReasonLabel(
    Language t,
    RepaymentReversalReason reason,
  ) => switch (reason) {
    RepaymentReversalReason.wrongAmount => t('Wrong amount', 'Maling halaga'),
    RepaymentReversalReason.wrongCustomer => t('Wrong customer', 'Maling suki'),
    RepaymentReversalReason.wrongMethod => t('Wrong method', 'Maling paraan'),
    RepaymentReversalReason.duplicateEntry => t(
      'Duplicate entry',
      'Dobleng entry',
    ),
  };

  Future<void> _showRepaymentDialog() async {
    final t = Language.of(context);
    final saved = await showDialog<SavedRepayment>(
      context: context,
      builder: (_) =>
          _RepaymentDialog(workspace: widget.workspace, customer: _customer),
    );
    if (saved != null && mounted) {
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved.changeGiven > 0
                ? t(
                    'Applied ${pesos(saved.applied)} · Change ${pesos(saved.changeGiven)} · Remaining ${pesos(saved.remainingBalance)}',
                    'Nabawas ${pesos(saved.applied)} · Sukli ${pesos(saved.changeGiven)} · Natitira ${pesos(saved.remainingBalance)}',
                  )
                : (saved.refundOwed > 0
                      ? t(
                          'Applied ${pesos(saved.applied)} · Refund owed ${pesos(saved.refundOwed)} · Remaining ${pesos(saved.remainingBalance)}',
                          'Nabawas ${pesos(saved.applied)} · Ibabalik na sukli ${pesos(saved.refundOwed)} · Natitira ${pesos(saved.remainingBalance)}',
                        )
                      : t(
                          'Applied ${pesos(saved.applied)} · Remaining ${pesos(saved.remainingBalance)}',
                          'Nabawas ${pesos(saved.applied)} · Natitira ${pesos(saved.remainingBalance)}',
                        )),
          ),
        ),
      );
    }
  }

  Future<void> _showReversalDialog(DebtActivityRecord record) async {
    final t = Language.of(context);
    var notesText = '';
    RepaymentReversalReason? selectedReason;
    String? dialogError;
    final reversed = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(t('Reverse repayment?', 'I-reverse ang bayad?')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t(
                    'This keeps the original record and restores ${pesos(-record.amountDelta)} to balance.',
                    'Mananatili ang dating tala at ibabalik ang ${pesos(-record.amountDelta)} sa utang.',
                  ),
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in RepaymentReversalReason.values)
                      ChoiceChip(
                        key: ValueKey('rev-reason-${r.code}'),
                        label: Text(_reversalReasonLabel(t, r)),
                        selected: selectedReason == r,
                        onSelected: (_) => setDialogState(() {
                          selectedReason = r;
                          dialogError = null;
                        }),
                      ),
                  ],
                ),
                gap,
                TextFormField(
                  key: const ValueKey('rev-notes'),
                  onChanged: (v) => notesText = v,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                  ),
                ),
                if (dialogError != null) ...[
                  gap,
                  Text(
                    dialogError!,
                    style: TextStyle(
                      color: context.colors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _saving ? null : () => Navigator.pop(dialog, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-reversal'),
              style: dialogDangerButtonStyle(dialog),
              onPressed: _saving
                  ? null
                  : () async {
                      if (selectedReason == null) {
                        setDialogState(() {
                          dialogError = t(
                            'Select a reason first.',
                            'Pumili muna ng dahilan.',
                          );
                        });
                        return;
                      }
                      setDialogState(() => _saving = true);
                      try {
                        await widget.workspace.reverseRepayment(
                          RepaymentReversalInput(
                            repaymentOperationId: record.operationId,
                            reason: selectedReason!,
                            notes: notesText,
                          ),
                        );
                        if (dialog.mounted) Navigator.pop(dialog, true);
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: Text(t('Reverse', 'I-reverse')),
            ),
          ],
        ),
      ),
    );
    if (reversed == true && mounted) {
      await _reload();
    }
  }

  Future<bool> _confirmLimitOverride(CreditLimitCheck check) async {
    final t = Language.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Credit limit exceeded', 'Lampas sa credit limit')),
        content: Text(
          t(
            'Proposed balance (${pesos(check.proposedBalance)}) exceeds the ${pesos(check.creditLimit!)} limit by ${pesos(check.exceededBy)}.',
            'Ang magiging utang (${pesos(check.proposedBalance)}) ay lampas nang ${pesos(check.exceededBy)} sa limit na ${pesos(check.creditLimit!)}.',
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('limit-cancel'),
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('limit-override-confirm'),
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Override & Confirm', 'Ituloy pa rin')),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<bool> _submitEntry({
    void Function(VoidCallback)? setSheetState,
  }) async {
    if (_saving) return false;
    final t = Language.of(context);
    void update(VoidCallback fn) {
      setState(fn);
      setSheetState?.call(() {});
    }

    final type = _entryType;
    if (type == null) {
      update(() {
        _error = t(
          'Choose an entry type first.',
          'Pumili muna ng uri ng entry.',
        );
      });
      return false;
    }

    if (type == ManualDebtEntryType.merchandise) {
      final checkout = widget.checkout;
      if (checkout == null) return false;
      checkout.reset();
      checkout.selectMethod(PaymentMethod.utang);
      checkout.selectCustomer(id: _customer.id, nickname: _customer.nickname);
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => Selection(checkout, scanner: widget.scanner),
        ),
      );
      if (mounted) await _reload();
      return true;
    }

    if (type == ManualDebtEntryType.openingBalance) {
      final res = validateOpeningBalanceInput(
        customerId: _customer.id,
        amountText: _amount.text,
        notes: _notes.text,
      );
      if (res.error != null) {
        update(() {
          _error = t(
            'Enter a valid amount above ₱0.00.',
            'Maglagay ng tamang halaga na mas mataas sa ₱0.00.',
          );
        });
        return false;
      }
      var input = res.value!;
      final limitCheck = evaluateCreditLimit(
        currentBalance: _customer.balance,
        addedDebt: input.amount,
        creditLimit: _customer.creditLimit,
      );
      if (limitCheck.exceedsLimit) {
        final override = await _confirmLimitOverride(limitCheck);
        if (!override || !mounted) return false;
        input = OpeningBalanceInput(
          customerId: input.customerId,
          amount: input.amount,
          notes: input.notes,
          limitOverride: true,
        );
      }
      update(() {
        _saving = true;
        _error = null;
      });
      try {
        await widget.workspace.recordOpeningBalance(input);
        _amount.clear();
        _notes.clear();
        await _reload();
        return true;
      } finally {
        if (mounted) update(() => _saving = false);
      }
    }

    // Balance correction
    final res = validateDebtCorrectionInput(
      customerId: _customer.id,
      amountText: _amount.text,
      reduceDebt: _reduceDebt,
      reason: _correctionReason,
      currentBalance: _customer.balance,
      notes: _notes.text,
    );
    if (res.error != null) {
      update(() {
        _error = switch (res.error!) {
          DebtEntryValidationError.missingReason => t(
            'Select a reason for this balance correction.',
            'Pumili ng dahilan para sa pagtatama.',
          ),
          DebtEntryValidationError.exceedsCurrentDebt => t(
            'Reduction cannot exceed current balance (${pesos(_customer.balance)}).',
            'Hindi maaaring lumampas ang bawas sa kasalukuyang utang.',
          ),
          _ => t(
            'Enter a valid amount above ₱0.00.',
            'Maglagay ng tamang halaga.',
          ),
        };
      });
      return false;
    }
    var input = res.value!;
    if (input.amountDelta > 0) {
      final limitCheck = evaluateCreditLimit(
        currentBalance: _customer.balance,
        addedDebt: input.amountDelta,
        creditLimit: _customer.creditLimit,
      );
      if (limitCheck.exceedsLimit) {
        final override = await _confirmLimitOverride(limitCheck);
        if (!override || !mounted) return false;
        input = DebtCorrectionInput(
          customerId: input.customerId,
          amountDelta: input.amountDelta,
          reason: input.reason,
          notes: input.notes,
          limitOverride: true,
        );
      }
    }
    update(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.recordDebtCorrection(input);
      _amount.clear();
      _notes.clear();
      await _reload();
      return true;
    } finally {
      if (mounted) update(() => _saving = false);
    }
  }

  Future<void> _showUtangEntrySheet() async {
    final t = Language.of(context);
    setState(() => _error = null);
    await showEntrySheet<void>(
      context,
      child: StatefulBuilder(
        builder: (sheet, setSheetState) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('Record utang entry', 'Magdagdag ng utang'),
                  style: sheet.strongStyle,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('entry-type-opening'),
                      label: Text(t('Opening balance', 'Panimulang utang')),
                      selected:
                          _entryType == ManualDebtEntryType.openingBalance,
                      onSelected: (_) => setSheetState(() {
                        _entryType = ManualDebtEntryType.openingBalance;
                        _error = null;
                      }),
                    ),
                    ChoiceChip(
                      key: const ValueKey('entry-type-merchandise'),
                      label: Text(t('Merchandise', 'Paninda')),
                      selected: _entryType == ManualDebtEntryType.merchandise,
                      onSelected: (_) => setSheetState(() {
                        _entryType = ManualDebtEntryType.merchandise;
                        _error = null;
                      }),
                    ),
                    ChoiceChip(
                      key: const ValueKey('entry-type-correction'),
                      label: Text(t('Adjustment', 'Pagtatama')),
                      selected:
                          _entryType == ManualDebtEntryType.balanceCorrection,
                      onSelected: (_) => setSheetState(() {
                        _entryType = ManualDebtEntryType.balanceCorrection;
                        _error = null;
                      }),
                    ),
                  ],
                ),
                if (_entryType == ManualDebtEntryType.balanceCorrection) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        key: const ValueKey('corr-reduce'),
                        label: Text(t('Reduce balance', 'Bawasan')),
                        selected: _reduceDebt,
                        onSelected: (_) =>
                            setSheetState(() => _reduceDebt = true),
                      ),
                      ChoiceChip(
                        key: const ValueKey('corr-increase'),
                        label: Text(t('Increase balance', 'Dagdagan')),
                        selected: !_reduceDebt,
                        onSelected: (_) =>
                            setSheetState(() => _reduceDebt = false),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final r in DebtCorrectionReason.values)
                        ChoiceChip(
                          key: ValueKey('debt-reason-${r.code}'),
                          label: Text(_reasonLabel(t, r)),
                          selected: _correctionReason == r,
                          onSelected: (_) =>
                              setSheetState(() => _correctionReason = r),
                        ),
                    ],
                  ),
                ],
                if (_entryType == ManualDebtEntryType.openingBalance ||
                    _entryType == ManualDebtEntryType.balanceCorrection) ...[
                  gap,
                  TextField(
                    key: const ValueKey('debt-entry-amount'),
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Amount (₱)', 'Halaga (₱)'),
                    ),
                  ),
                  gap,
                  TextField(
                    key: const ValueKey('debt-entry-notes'),
                    controller: _notes,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    ),
                  ),
                ],
                if (_error != null) ...[
                  gap,
                  Text(
                    _error!,
                    style: TextStyle(
                      color: sheet.colors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('submit-debt-entry'),
                  onPressed: _saving
                      ? null
                      : () async {
                          final ok = await _submitEntry(
                            setSheetState: setSheetState,
                          );
                          if (ok && sheet.mounted) {
                            Navigator.pop(sheet);
                          }
                        },
                  child: Text(
                    _entryType == ManualDebtEntryType.merchandise
                        ? t(
                            'Open Checkout on Utang',
                            'Buksan ang Benta (Utang)',
                          )
                        : t('Save Entry', 'I-save'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: _customer.nickname,
      activeTab: AppTab.customers,
      showBottomNav: false,
      back: _saving ? null : () => Navigator.maybePop(context),
      trailing: IconButton(
        key: const ValueKey('delete-or-archive-customer'),
        tooltip: t('Delete or archive', 'Burahin o i-archive'),
        onPressed: _saving ? null : _deleteOrArchiveCustomer,
        icon: Icon(Icons.delete_outline, color: context.colors.danger),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _customer.isOverLimit
                  ? context.colors.dangerSoft
                  : (_customer.balance > 0
                        ? context.colors.warningSoft
                        : context.colors.primarySoft),
              borderRadius: corners,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t('Current utang balance', 'Kasalukuyang utang')),
                MoneyText(
                  pesos(_customer.balance),
                  style: context.amountStyle.copyWith(
                    fontSize: 28,
                    color: _customer.isOverLimit
                        ? context.colors.danger
                        : (_customer.balance > 0
                              ? context.colors.warning
                              : context.colors.primaryStrong),
                  ),
                ),
                if (_customer.creditLimit != null) ...[
                  const SizedBox(height: 6),
                  if (_customer.creditLimit! > 0) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 5,
                        value: (_customer.balance / _customer.creditLimit!)
                            .clamp(0.0, 1.0),
                        backgroundColor: context.colors.border.withValues(
                          alpha: 0.45,
                        ),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _customer.isOverLimit
                              ? context.colors.danger
                              : (_customer.balance * 10 >=
                                        _customer.creditLimit! * 8
                                    ? context.colors.warning
                                    : context.colors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${t("Credit limit", "Limit ng utang")}: ${pesos(_customer.creditLimit!)}',
                        style: context.strongStyle.copyWith(fontSize: 13.5),
                      ),
                      Text(
                        _customer.isOverLimit
                            ? '${t("Over limit by", "Lampas nang")}: ${pesos(_customer.overLimitBy)}'
                            : '${t("Available credit", "Natitirang credit")}: ${pesos(_customer.availableCredit!)}',
                        key: const ValueKey('customer-available-credit'),
                        style: TextStyle(
                          color: _customer.isOverLimit
                              ? context.colors.danger
                              : context.colors.primaryStrong,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
                if (_customer.mobile != null ||
                    _customer.address != null ||
                    _customer.notes != null) ...[
                  const SizedBox(height: 8),
                  if (_customer.mobile != null)
                    _CustomerInfoRow(
                      icon: Icons.phone_outlined,
                      text: _customer.mobile!,
                    ),
                  if (_customer.address != null)
                    _CustomerInfoRow(
                      icon: Icons.location_on_outlined,
                      text: _customer.address!,
                    ),
                  if (_customer.notes != null)
                    _CustomerInfoRow(
                      icon: Icons.notes_outlined,
                      text: _customer.notes!,
                    ),
                ],
                const SizedBox(height: 10),
                if (_customer.balance > 0) ...[
                  FilledButton.icon(
                    key: const ValueKey('record-repayment-button'),
                    onPressed: _showRepaymentDialog,
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(t('Record Payment', 'Tanggapin ang bayad')),
                  ),
                  const SizedBox(height: 8),
                ],
                OutlinedButton.icon(
                  key: const ValueKey('open-utang-entry-sheet'),
                  onPressed: _saving ? null : _showUtangEntrySheet,
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(t('Record utang entry', 'Magdagdag ng utang')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<DigitalRefundRecord>>(
            future: _refundsFuture,
            builder: (context, snapshot) {
              final pending = (snapshot.data ?? const [])
                  .where((r) => !r.settled)
                  .toList();
              if (pending.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.colors.warningSoft,
                    borderRadius: corners,
                    border: Border.all(
                      color: context.colors.warning.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        t(
                          'Pending digital overpayment refunds',
                          'Mga kailangang ibalik na digital sukli',
                        ),
                        style: context.strongStyle,
                      ),
                      const SizedBox(height: 8),
                      for (final r in pending)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${r.method.toUpperCase()} · ${pesos(r.amountDue)} (${r.businessDate})',
                                ),
                              ),
                              FilledButton.tonal(
                                key: ValueKey(
                                  'settle-refund-${r.refundOperationId}',
                                ),
                                onPressed: _saving
                                    ? null
                                    : () => _settleDigitalRefund(r),
                                child: Text(t('Mark Settled', 'Nabayaran na')),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          Text(
            t('Activity', 'Mga transaksyon'),
            style: context.strongStyle.copyWith(fontSize: 15.5),
          ),
          const SizedBox(height: 6),
          FutureBuilder<List<DebtActivityRecord>>(
            future: _activityFuture,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text(
                  t(
                    'Could not load utang activity. Please retry.',
                    'Hindi mabuksan ang mga transaksyon. Subukang muli.',
                  ),
                  style: TextStyle(color: context.colors.danger),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const SariLoadingView();
              }
              final items = snapshot.data ?? const [];
              if (items.isEmpty) {
                return Text(
                  t('No utang activity yet.', 'Wala pang utang sa ngayon.'),
                  style: TextStyle(color: context.colors.textSecondary),
                );
              }
              return Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: corners,
                          border: Border.all(color: context.colors.border),
                          boxShadow: context.cardShadow,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${item.sequence} · ${_activityTitle(t, item)}',
                                    style: context.strongStyle.copyWith(
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.businessDate,
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (item.notes != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.notes!,
                                      style: context.captionStyle,
                                    ),
                                  ],
                                  if (item.paymentChange != null &&
                                      item.paymentChange! > 0) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      '${t("Received", "Natanggap")} ${pesos(item.paymentReceived!)} · ${t("Change", "Sukli")} ${pesos(item.paymentChange!)}',
                                      style: context.captionStyle,
                                    ),
                                  ],
                                  if (item.isReversed) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      t('Reversed', 'Na-reverse na'),
                                      style: TextStyle(
                                        color: context.colors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                MoneyText(
                                  signedPesos(item.amountDelta),
                                  style: context.strongStyle.copyWith(
                                    fontSize: 15.5,
                                    color: item.amountDelta > 0
                                        ? context.colors.warning
                                        : context.colors.primaryStrong,
                                  ),
                                ),
                                if (item.isReversibleRepayment)
                                  TextButton(
                                    key: ValueKey(
                                      'reverse-repayment-${item.sequence}',
                                    ),
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(0, 32),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                    ),
                                    onPressed: () => _showReversalDialog(item),
                                    child: Text(t('Reverse', 'I-reverse')),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CustomerInfoRow extends StatelessWidget {
  const _CustomerInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: c.textSecondary),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: c.textSecondary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _RepaymentDialog extends StatefulWidget {
  const _RepaymentDialog({required this.workspace, required this.customer});

  final StoreWorkspace workspace;
  final CustomerAccount customer;

  @override
  State<_RepaymentDialog> createState() => _RepaymentDialogState();
}

class _RepaymentDialogState extends State<_RepaymentDialog> {
  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  String _method = 'cash';
  bool _walletVerified = false;
  bool _submitting = false;
  String? _dialogError;

  @override
  void dispose() {
    _amountController.dispose();
    _refController.dispose();
    super.dispose();
  }

  void _fillFullBalance() {
    final text = decimalAmount(widget.customer.balance);
    setState(() {
      _amountController.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
      _dialogError = null;
    });
  }

  Future<void> _submit() async {
    if (_submitting) return;
    final t = Language.of(context);
    final res = validateRepaymentInput(
      customerId: widget.customer.id,
      method: _method,
      amountText: _amountController.text,
      currentBalance: widget.customer.balance,
      reference: _refController.text,
      walletVerified: _walletVerified,
    );
    if (res.error != null) {
      setState(() {
        _dialogError = switch (res.error!) {
          RepaymentValidationError.noDebtOwed => t(
            'No utang balance left to pay.',
            'Walang natitirang utang.',
          ),
          RepaymentValidationError.invalidAmount => t(
            'Enter a valid amount above ₱0.00.',
            'Maglagay ng tamang halaga.',
          ),
          RepaymentValidationError.walletNotVerified => t(
            'Confirm you checked the e-wallet receipt first.',
            'Kumpirmahin muna ang bayad sa e-wallet.',
          ),
          RepaymentValidationError.walletExceedsDebt => t(
            'E-wallet payment cannot exceed current balance.',
            'Hindi maaaring lumampas sa utang ang bayad sa e-wallet.',
          ),
        };
      });
      return;
    }
    setState(() {
      _submitting = true;
      _dialogError = null;
    });
    try {
      final recorded = await widget.workspace.recordRepayment(res.value!);
      if (mounted) Navigator.pop(context, recorded);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _dialogError = t(
          'Could not save payment. Please retry.',
          'Hindi na-save ang bayad. Subukang muli.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final isWallet = _method == 'gcash' || _method == 'maya';
    final parsed = parseCash(_amountController.text.trim());
    final preview =
        (parsed != null && parsed > 0 && widget.customer.balance > 0)
        ? calculateRepaymentPreview(
            currentBalance: widget.customer.balance,
            received: parsed,
            method: _method,
          )
        : null;

    return AlertDialog(
      title: Text(t('Record Repayment', 'Tanggapin ang bayad')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${t("Balance owed", "Utang")}: ${pesos(widget.customer.balance)}',
                    style: context.strongStyle.copyWith(fontSize: 15.5),
                  ),
                ),
                if (widget.customer.balance > 0)
                  TextButton(
                    key: const ValueKey('repay-full-balance'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: _submitting ? null : _fillFullBalance,
                    child: Text(t('Full', 'Buo')),
                  ),
              ],
            ),
            gap,
            Wrap(
              spacing: 6,
              children: [
                for (final m in const ['cash', 'gcash', 'maya'])
                  ChoiceChip(
                    key: ValueKey('repay-method-$m'),
                    showCheckmark: false,
                    side: BorderSide(
                      color: _method == m ? c.primary : c.border,
                      width: _method == m ? 1.5 : 1,
                    ),
                    label: Text(
                      switch (m) {
                        'cash' => 'Cash',
                        'gcash' => 'GCash',
                        _ => 'Maya',
                      },
                      style: TextStyle(
                        fontWeight: _method == m
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: _method == m ? c.primaryStrong : c.textPrimary,
                      ),
                    ),
                    selected: _method == m,
                    onSelected: _submitting
                        ? null
                        : (_) => setState(() {
                            _method = m;
                            _walletVerified = false;
                            _dialogError = null;
                          }),
                  ),
              ],
            ),
            gap,
            TextField(
              key: const ValueKey('repay-amount'),
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _dialogError = null),
              decoration: InputDecoration(
                isDense: true,
                labelText: t('Amount received (₱)', 'Natanggap (₱)'),
              ),
            ),
            if (preview != null) ...[
              gap,
              Container(
                key: const ValueKey('repay-preview'),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: preview.refundOwed > 0 ? c.warningSoft : c.primarySoft,
                  borderRadius: controlCorners,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!isWallet)
                      Text(
                        '${t("Applied", "Ibabawas")}: ${pesos(preview.applied)} · ${t("Change", "Sukli")}: ${pesos(preview.changeGiven)}',
                        style: context.strongStyle.copyWith(fontSize: 14.5),
                      )
                    else
                      Text(
                        '${t("Applied", "Ibabawas")}: ${pesos(preview.applied)}',
                        style: context.strongStyle.copyWith(fontSize: 14.5),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '${t("Remaining debt", "Natitirang utang")}: ${pesos(preview.remainingBalance)}',
                      style: TextStyle(
                        color: c.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (preview.refundOwed > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${t("Digital refund owed", "Digital sukli na ibabalik")}: ${pesos(preview.refundOwed)}',
                        style: TextStyle(
                          color: c.warning,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (isWallet) ...[
              gap,
              TextField(
                key: const ValueKey('repay-reference'),
                controller: _refController,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: t('Reference (optional)', 'Reference (opsyonal)'),
                ),
              ),
              CheckboxListTile(
                key: const ValueKey('repay-wallet-verified'),
                contentPadding: EdgeInsets.zero,
                value: _walletVerified,
                onChanged: _submitting
                    ? null
                    : (v) => setState(() => _walletVerified = v ?? false),
                title: Text(
                  t(
                    'I checked the e-wallet receipt',
                    'Nasuri ko ang bayad sa e-wallet',
                  ),
                ),
              ),
            ],
            if (_dialogError != null) ...[
              gap,
              Text(
                _dialogError!,
                style: TextStyle(color: c.danger, fontWeight: FontWeight.bold),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          child: Text(t('Cancel', 'Kanselahin')),
        ),
        FilledButton(
          key: const ValueKey('confirm-repayment'),
          style: dialogConfirmButtonStyle(context),
          onPressed: _submitting ? null : _submit,
          child: Text(
            _submitting
                ? t('Saving...', 'Sine-save...')
                : t('Save Payment', 'I-save ang bayad'),
          ),
        ),
      ],
    );
  }
}
