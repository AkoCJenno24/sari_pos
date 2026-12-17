import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/barcode_scanner.dart';
import '../../catalog/application/store_workspace.dart';
import '../../checkout/application/checkout.dart';
import '../../checkout/domain/sale.dart';
import '../../checkout/presentation/selection.dart';
import '../domain/customer.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage(
    this.workspace, {
    super.key,
    this.checkout,
    this.scanner = const OfflineBarcodeScanner(),
  });

  final StoreWorkspace workspace;
  final Checkout? checkout;
  final BarcodeScanner scanner;

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  late Future<List<CustomerAccount>> _customersFuture = widget.workspace
      .listCustomers();

  void _reload() {
    setState(() {
      _customersFuture = widget.workspace.listCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Customers & Utang', 'Mga suki at utang'),
      activeTab: AppTab.customers,
      back: () => Navigator.maybePop(context),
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
          if (snapshot.hasError) {
            return Center(
              child: FilledButton(
                onPressed: _reload,
                child: Text(t('Retry', 'Subukang muli')),
              ),
            );
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final customers = snapshot.data ?? const [];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: customers.isEmpty
                    ? Center(
                        child: Text(
                          t(
                            'No customers yet. Add a suki using just a nickname.',
                            'Wala pang suki. Magdagdag gamit ang palayaw lang.',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(top: 4, bottom: 56),
                        itemCount: customers.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final c = customers[index];
                          final colors = context.colors;
                          final hasDebt = c.balance > 0;
                          return Material(
                            color: colors.surface,
                            borderRadius: corners,
                            child: InkWell(
                              key: ValueKey('customer-card-${c.nickname}'),
                              borderRadius: corners,
                              onTap: () async {
                                await Navigator.push<void>(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => CustomerDetailPage(
                                      widget.workspace,
                                      c,
                                      checkout: widget.checkout,
                                      scanner: widget.scanner,
                                    ),
                                  ),
                                );
                                if (mounted) _reload();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  borderRadius: corners,
                                  border: Border.all(color: colors.border),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: hasDebt
                                          ? colors.warningSoft
                                          : colors.primarySoft,
                                      child: Icon(
                                        Icons.person_outline,
                                        color: hasDebt
                                            ? colors.warning
                                            : colors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.nickname,
                                            style: context.strongStyle,
                                          ),
                                          MoneyText(
                                            pesos(c.balance),
                                            style: TextStyle(
                                              color: hasDebt
                                                  ? colors.warning
                                                  : colors.primaryStrong,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (c.creditLimit != null)
                                            Text(
                                              '${t("Limit", "Limit")}: ${pesos(c.creditLimit!)}',
                                              style: TextStyle(
                                                color: colors.textSecondary,
                                                fontSize: 13,
                                              ),
                                            ),
                                          if (c.mobile != null) Text(c.mobile!),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: colors.textSecondary,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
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

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Add Customer', 'Magdagdag ng suki'),
      activeTab: AppTab.customers,
      showBottomNav: false,
      back: _saving ? null : () => Navigator.maybePop(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              children: [
                Text(
                  t(
                    'Only a nickname is required. All other details are optional.',
                    'Palayaw lang ang kailangan. Opsyonal ang iba pang detalye.',
                  ),
                ),
                const SizedBox(height: 12),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.colors.dangerSoft,
                      borderRadius: corners,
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
                TextField(
                  key: const ValueKey('customer-nickname'),
                  controller: _nickname,
                  decoration: InputDecoration(
                    labelText: t('Nickname', 'Palayaw'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('customer-mobile'),
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: t('Mobile (optional)', 'Numero (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('customer-address'),
                  controller: _address,
                  decoration: InputDecoration(
                    labelText: t('Address (optional)', 'Tirahan (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('customer-limit'),
                  controller: _limit,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: t(
                      'Credit limit (₱, optional)',
                      'Limit ng utang (₱, opsyonal)',
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('customer-notes'),
                  controller: _notes,
                  decoration: InputDecoration(
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          gap,
          FilledButton(
            key: const ValueKey('save-customer'),
            onPressed: _saving ? null : _save,
            child: Text(t('Save Customer', 'I-save ang suki')),
          ),
        ],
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
    final all = await widget.workspace.listCustomers();
    final updated = all.where((c) => c.id == _customer.id).firstOrNull;
    if (!mounted) return;
    setState(() {
      if (updated != null) _customer = updated;
      _activityFuture = widget.workspace.listCustomerActivity(_customer.id);
    });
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

  String _activityTitle(Language t, DebtActivityRecord record) =>
      switch (record.kind) {
        'opening_balance' => t('Opening balance', 'Panimulang utang'),
        'sale' => t('Merchandise sale', 'Benta sa utang'),
        'repayment' => t(
          'Repayment (${record.paymentMethod ?? 'cash'})',
          'Bayad sa utang (${record.paymentMethod ?? 'cash'})',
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
    var amountText = '';
    var refText = '';
    var method = 'cash';
    var walletVerified = false;
    String? dialogError;
    final saved = await showDialog<SavedRepayment>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isWallet = method == 'gcash' || method == 'maya';
          final parsed = parseCash(amountText.trim());
          final preview =
              (!isWallet &&
                  parsed != null &&
                  parsed > 0 &&
                  _customer.balance > 0)
              ? calculateCashRepayment(
                  currentBalance: _customer.balance,
                  received: parsed,
                )
              : null;
          return AlertDialog(
            title: Text(t('Record Repayment', 'Tanggapin ang bayad')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${t("Balance owed", "Utang")}: ${pesos(_customer.balance)}',
                    style: strong,
                  ),
                  gap,
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final m in const ['cash', 'gcash', 'maya'])
                        ChoiceChip(
                          key: ValueKey('repay-method-$m'),
                          label: Text(switch (m) {
                            'cash' => 'Cash',
                            'gcash' => 'GCash',
                            _ => 'Maya',
                          }),
                          selected: method == m,
                          onSelected: (_) => setDialogState(() {
                            method = m;
                            walletVerified = false;
                            dialogError = null;
                          }),
                        ),
                    ],
                  ),
                  gap,
                  TextFormField(
                    key: const ValueKey('repay-amount'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (v) => setDialogState(() => amountText = v),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Amount received (₱)', 'Natanggap (₱)'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (preview != null) ...[
                    gap,
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: context.colors.primarySoft,
                        borderRadius: corners,
                      ),
                      child: Text(
                        '${t("Applied", "Ibabawas")}: ${pesos(preview.applied)} · ${t("Change", "Sukli")}: ${pesos(preview.changeGiven)}',
                        style: context.strongStyle,
                      ),
                    ),
                  ],
                  if (isWallet) ...[
                    gap,
                    TextFormField(
                      key: const ValueKey('repay-reference'),
                      onChanged: (v) => refText = v,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: t(
                          'Reference (optional)',
                          'Reference (opsyonal)',
                        ),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    CheckboxListTile(
                      key: const ValueKey('repay-wallet-verified'),
                      contentPadding: EdgeInsets.zero,
                      value: walletVerified,
                      onChanged: (v) =>
                          setDialogState(() => walletVerified = v ?? false),
                      title: Text(
                        t(
                          'I checked the e-wallet receipt',
                          'Nasuri ko ang bayad sa e-wallet',
                        ),
                      ),
                    ),
                  ],
                  if (dialogError != null) ...[
                    gap,
                    Text(
                      dialogError!,
                      style: const TextStyle(
                        color: error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: Text(t('Cancel', 'Kanselahin')),
              ),
              FilledButton(
                key: const ValueKey('confirm-repayment'),
                onPressed: () async {
                  final res = validateRepaymentInput(
                    customerId: _customer.id,
                    method: method,
                    amountText: amountText,
                    currentBalance: _customer.balance,
                    reference: refText,
                    walletVerified: walletVerified,
                  );
                  if (res.error != null) {
                    setDialogState(() {
                      dialogError = switch (res.error!) {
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
                  final recorded = await widget.workspace.recordRepayment(
                    res.value!,
                  );
                  if (dialog.mounted) Navigator.pop(dialog, recorded);
                },
                child: Text(t('Save Payment', 'I-save ang bayad')),
              ),
            ],
          );
        },
      ),
    );
    if (saved != null && mounted) {
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            saved.changeGiven > 0
                ? t(
                    'Applied ${pesos(saved.applied)} · Change ${pesos(saved.changeGiven)}',
                    'Nabawas ${pesos(saved.applied)} · Sukli ${pesos(saved.changeGiven)}',
                  )
                : t(
                    'Recorded ${pesos(saved.applied)} repayment',
                    'Na-save ang bayad na ${pesos(saved.applied)}',
                  ),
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
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (dialogError != null) ...[
                  gap,
                  Text(
                    dialogError!,
                    style: const TextStyle(
                      color: error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-reversal'),
              onPressed: () async {
                if (selectedReason == null) {
                  setDialogState(() {
                    dialogError = t(
                      'Select a reason first.',
                      'Pumili muna ng dahilan.',
                    );
                  });
                  return;
                }
                await widget.workspace.reverseRepayment(
                  RepaymentReversalInput(
                    repaymentOperationId: record.operationId,
                    reason: selectedReason!,
                    notes: notesText,
                  ),
                );
                if (dialog.mounted) Navigator.pop(dialog, true);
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
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Override & Confirm', 'Ituloy pa rin')),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _submitEntry() async {
    if (_saving) return;
    final t = Language.of(context);
    final type = _entryType;
    if (type == null) {
      setState(() {
        _error = t(
          'Choose an entry type first.',
          'Pumili muna ng uri ng entry.',
        );
      });
      return;
    }

    if (type == ManualDebtEntryType.merchandise) {
      final checkout = widget.checkout;
      if (checkout == null) return;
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
      return;
    }

    if (type == ManualDebtEntryType.openingBalance) {
      final res = validateOpeningBalanceInput(
        customerId: _customer.id,
        amountText: _amount.text,
        notes: _notes.text,
      );
      if (res.error != null) {
        setState(() {
          _error = t(
            'Enter a valid amount above ₱0.00.',
            'Maglagay ng tamang halaga na mas mataas sa ₱0.00.',
          );
        });
        return;
      }
      var input = res.value!;
      final limitCheck = evaluateCreditLimit(
        currentBalance: _customer.balance,
        addedDebt: input.amount,
        creditLimit: _customer.creditLimit,
      );
      if (limitCheck.exceedsLimit) {
        final override = await _confirmLimitOverride(limitCheck);
        if (!override || !mounted) return;
        input = OpeningBalanceInput(
          customerId: input.customerId,
          amount: input.amount,
          notes: input.notes,
          limitOverride: true,
        );
      }
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        await widget.workspace.recordOpeningBalance(input);
        _amount.clear();
        _notes.clear();
        await _reload();
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      return;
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
      setState(() {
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
      return;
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
        if (!override || !mounted) return;
        input = DebtCorrectionInput(
          customerId: input.customerId,
          amountDelta: input.amountDelta,
          reason: input.reason,
          notes: input.notes,
          limitOverride: true,
        );
      }
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.workspace.recordDebtCorrection(input);
      _amount.clear();
      _notes.clear();
      await _reload();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: _customer.nickname,
      activeTab: AppTab.customers,
      showBottomNav: false,
      back: _saving ? null : () => Navigator.maybePop(context),
      child: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _customer.balance > 0
                  ? context.colors.warningSoft
                  : context.colors.primarySoft,
              borderRadius: corners,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('Current utang balance', 'Kasalukuyang utang')),
                MoneyText(
                  pesos(_customer.balance),
                  style: context.amountStyle.copyWith(
                    fontSize: 32,
                    color: _customer.balance > 0
                        ? context.colors.warning
                        : context.colors.primaryStrong,
                  ),
                ),
                if (_customer.creditLimit != null)
                  Text(
                    '${t("Credit limit", "Limit ng utang")}: ${pesos(_customer.creditLimit!)}',
                    style: context.strongStyle,
                  ),
                if (_customer.mobile != null) Text(_customer.mobile!),
                if (_customer.address != null) Text(_customer.address!),
                if (_customer.notes != null) Text(_customer.notes!),
                if (_customer.balance > 0) ...[
                  gap,
                  FilledButton.icon(
                    key: const ValueKey('record-repayment-button'),
                    onPressed: _showRepaymentDialog,
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(t('Record Payment', 'Tanggapin ang bayad')),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: corners,
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('Record utang entry', 'Magdagdag ng utang'),
                  style: context.strongStyle,
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      key: const ValueKey('entry-type-opening'),
                      label: Text(t('Opening balance', 'Panimulang utang')),
                      selected:
                          _entryType == ManualDebtEntryType.openingBalance,
                      onSelected: (_) => setState(() {
                        _entryType = ManualDebtEntryType.openingBalance;
                        _error = null;
                      }),
                    ),
                    ChoiceChip(
                      key: const ValueKey('entry-type-merchandise'),
                      label: Text(t('Merchandise', 'Paninda')),
                      selected: _entryType == ManualDebtEntryType.merchandise,
                      onSelected: (_) => setState(() {
                        _entryType = ManualDebtEntryType.merchandise;
                        _error = null;
                      }),
                    ),
                    ChoiceChip(
                      key: const ValueKey('entry-type-correction'),
                      label: Text(t('Adjustment', 'Pagtatama')),
                      selected:
                          _entryType == ManualDebtEntryType.balanceCorrection,
                      onSelected: (_) => setState(() {
                        _entryType = ManualDebtEntryType.balanceCorrection;
                        _error = null;
                      }),
                    ),
                  ],
                ),
                if (_entryType == ManualDebtEntryType.balanceCorrection) ...[
                  gap,
                  Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        key: const ValueKey('corr-reduce'),
                        label: Text(t('Reduce balance', 'Bawasan')),
                        selected: _reduceDebt,
                        onSelected: (_) => setState(() => _reduceDebt = true),
                      ),
                      ChoiceChip(
                        key: const ValueKey('corr-increase'),
                        label: Text(t('Increase balance', 'Dagdagan')),
                        selected: !_reduceDebt,
                        onSelected: (_) => setState(() => _reduceDebt = false),
                      ),
                    ],
                  ),
                  gap,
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
                              setState(() => _correctionReason = r),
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
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  gap,
                  TextField(
                    key: const ValueKey('debt-entry-notes'),
                    controller: _notes,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
                if (_error != null) ...[
                  gap,
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                gap,
                FilledButton(
                  key: const ValueKey('submit-debt-entry'),
                  onPressed: _saving ? null : _submitEntry,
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
          ),
          const SizedBox(height: 16),
          Text(t('Activity', 'Mga transaksyon'), style: strong),
          gap,
          FutureBuilder<List<DebtActivityRecord>>(
            future: _activityFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? const [];
              if (items.isEmpty) {
                return Text(
                  t('No utang activity yet.', 'Wala pang utang sa ngayon.'),
                );
              }
              return Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: corners,
                          border: Border.all(color: context.colors.border),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${item.sequence} · ${_activityTitle(t, item)}',
                                    style: context.strongStyle,
                                  ),
                                  Text(
                                    item.businessDate,
                                    style: TextStyle(
                                      color: context.colors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (item.notes != null) Text(item.notes!),
                                  if (item.paymentChange != null &&
                                      item.paymentChange! > 0)
                                    Text(
                                      '${t("Received", "Natanggap")} ${pesos(item.paymentReceived!)} · ${t("Change", "Sukli")} ${pesos(item.paymentChange!)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  if (item.isReversed)
                                    Text(
                                      t('Reversed', 'Na-reverse na'),
                                      style: TextStyle(
                                        color: context.colors.danger,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                MoneyText(
                                  signedPesos(item.amountDelta),
                                  style: context.strongStyle.copyWith(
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
