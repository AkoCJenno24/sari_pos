import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../history/domain/phase3_extensions.dart';
import '../domain/cash_and_expenses.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage(this.workspace, {super.key, this.autoFocusAmount = false});
  final StoreWorkspace workspace;
  final bool autoFocusAmount;

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  String _category = '';
  String _method = 'cash'; // Cash preselected by default per POS-013.
  bool _saving = false;
  String? _error;
  late Future<List<ExpenseRecord>> _historyFuture = widget.workspace
      .listExpenses();

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _historyFuture = widget.workspace.listExpenses();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final t = Language.of(context);
    final result = validateExpenseInput(
      amountText: _amount.text,
      category: _category,
      method: _method,
      notes: _notes.text,
    );
    if (result.error != null) {
      setState(() {
        _error = switch (result.error!) {
          ExpenseValidationError.invalidAmount => t(
            'Enter a valid expense amount above ₱0.00.',
            'Maglagay ng tamang halaga na mas mataas sa ₱0.00.',
          ),
          ExpenseValidationError.blankCategory => t(
            'Select an expense category.',
            'Pumili ng kategorya ng gastos.',
          ),
          ExpenseValidationError.invalidMethod => t(
            'Select a valid payment method.',
            'Pumili ng tamang paraan ng bayad.',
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
      await widget.workspace.recordExpense(result.value!);
      _amount.clear();
      _notes.clear();
      _reload();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Could not save expense. Check storage and retry.',
          'Hindi na-save ang gastos. Subukang muli.',
        );
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _correctionReasonLabel(Language t, ExpenseCorrectionReason reason) =>
      switch (reason) {
        ExpenseCorrectionReason.wrongAmount => t(
          'Wrong amount',
          'Maling halaga',
        ),
        ExpenseCorrectionReason.wrongCategory => t(
          'Wrong category',
          'Maling kategorya',
        ),
        ExpenseCorrectionReason.wrongMethod => t(
          'Wrong payment method',
          'Maling paraan ng bayad',
        ),
        ExpenseCorrectionReason.duplicateEntry => t(
          'Duplicate entry',
          'Dobleng entry',
        ),
      };

  Future<void> _showCorrectExpenseDialog(ExpenseRecord item) async {
    if (_saving) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    ExpenseCorrectionReason? reason;
    var notes = '';
    String? dialogErr;
    var submitting = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            t(
              'Correct Expense #${item.sequence}',
              'Itama ang Gastos #${item.sequence}',
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t(
                    'Reverses ${pesos(item.amount)} (${item.category}) while keeping the original entry in history.',
                    'Ibabalik ang ${pesos(item.amount)} (${item.category}) habang nakatago pa rin ang orihinal sa history.',
                  ),
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final r in ExpenseCorrectionReason.values)
                      ChoiceChip(
                        key: ValueKey('expense-corr-reason-${r.code}'),
                        label: Text(_correctionReasonLabel(t, r)),
                        selected: reason == r,
                        onSelected: (_) => setDialogState(() {
                          reason = r;
                          dialogErr = null;
                        }),
                      ),
                  ],
                ),
                gap,
                TextFormField(
                  onChanged: (v) => notes = v,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                  ),
                ),
                if (dialogErr != null) ...[
                  gap,
                  Text(
                    dialogErr!,
                    style: TextStyle(color: context.colors.danger),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: submitting ? null : () => Navigator.pop(dialog, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-correct-expense'),
              style: dialogDangerButtonStyle(dialog),
              onPressed: submitting
                  ? null
                  : () async {
                      if (reason == null) {
                        setDialogState(() {
                          dialogErr = t(
                            'Select a correction reason.',
                            'Pumili ng dahilan ng pagtatama.',
                          );
                        });
                        return;
                      }
                      setDialogState(() => submitting = true);
                      try {
                        await widget.workspace.correctExpense(
                          ExpenseCorrectionInput(
                            expenseOperationId: item.operationId,
                            reason: reason,
                            notes: notes.trim().isEmpty ? null : notes.trim(),
                          ),
                        );
                        if (dialog.mounted) Navigator.pop(dialog, true);
                      } on StateError {
                        setDialogState(() {
                          submitting = false;
                          dialogErr = t(
                            'This expense was already corrected.',
                            'Naitama na ang gastos na ito.',
                          );
                        });
                      } catch (_) {
                        setDialogState(() {
                          submitting = false;
                          dialogErr = t(
                            'Could not correct expense. Retry.',
                            'Hindi naitama ang gastos. Subukang muli.',
                          );
                        });
                      }
                    },
              child: Text(t('Reverse Expense', 'Ibalik ang gastos')),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Expense #${item.sequence} reversed.',
              'Naibalik ang gastos #${item.sequence}.',
            ),
          ),
        ),
      );
      setState(() {
        _historyFuture = widget.workspace.listExpenses();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Expenses', 'Mga gastos'),
      maxContentWidth: 640,
      back: _saving ? null : () => Navigator.maybePop(context),
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 56),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: corners,
              border: Border.all(color: context.colors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t('Record expense', 'Magtala ng gastos'),
                  style: context.strongStyle,
                ),
                Text(
                  t(
                    'Date and time are recorded automatically. Notes are optional.',
                    'Awtomatikong naitatala ang petsa at oras. Opsyonal ang tala.',
                  ),
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('expense-amount'),
                  controller: _amount,
                  autofocus: widget.autoFocusAmount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Amount (₱)', 'Halaga (₱)'),
                  ),
                ),
                gap,
                Text(
                  t('Payment source', 'Pinanggalingan ng bayad'),
                  style: strong,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final m in const ['cash', 'gcash', 'maya'])
                      ChoiceChip(
                        key: ValueKey('expense-method-$m'),
                        visualDensity: VisualDensity.compact,
                        label: Text(switch (m) {
                          'cash' => 'Cash',
                          'gcash' => 'GCash',
                          _ => 'Maya',
                        }),
                        selected: _method == m,
                        onSelected: (_) => setState(() => _method = m),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _method == 'cash'
                      ? t('Deducts from cash drawer.', 'Ibawas sa cash drawer.')
                      : t(
                          'Wallet payment — no cash drawer change.',
                          'Bayad sa wallet — walang bawas sa cash drawer.',
                        ),
                  style: TextStyle(
                    color: context.colors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                gap,
                Text(
                  t('Category (required)', 'Kategorya (kailangan)'),
                  style: strong,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final cat in expenseCategories)
                      ChoiceChip(
                        key: ValueKey('expense-cat-$cat'),
                        visualDensity: VisualDensity.compact,
                        label: Text(cat),
                        selected: _category == cat,
                        onSelected: (_) => setState(() {
                          _category = cat;
                          _error = null;
                        }),
                      ),
                  ],
                ),
                gap,
                TextField(
                  key: const ValueKey('expense-notes'),
                  controller: _notes,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                  ),
                ),
                if (_error != null) ...[
                  gap,
                  Text(
                    _error!,
                    style: TextStyle(
                      color: context.colors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                gap,
                FilledButton(
                  key: const ValueKey('save-expense'),
                  onPressed: _saving ? null : _save,
                  child: Text(t('Save Expense', 'I-save ang gastos')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t('Recent expenses & corrections', 'Mga gastos at pagtatama'),
            style: strong,
          ),
          gap,
          FutureBuilder<List<ExpenseRecord>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: SariLoadingView(),
                );
              }
              final items = snapshot.data ?? const [];
              if (items.isEmpty) {
                return SariEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: t(
                    'No expenses recorded yet.',
                    'Wala pang naitalang gastos.',
                  ),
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
                                    '#${item.sequence} · ${item.category} (${item.method})',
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
                                ],
                              ),
                            ),
                            MoneyText(
                              pesos(item.amount),
                              style: context.strongStyle.copyWith(
                                color: context.colors.danger,
                              ),
                            ),
                            IconButton(
                              key: ValueKey(
                                'correct-expense-${item.operationId}',
                              ),
                              tooltip: t('Correct expense', 'Itama ang gastos'),
                              onPressed: () => _showCorrectExpenseDialog(item),
                              icon: Icon(
                                Icons.undo_rounded,
                                size: 20,
                                color: context.colors.textSecondary,
                              ),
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
