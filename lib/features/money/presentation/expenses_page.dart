import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../domain/cash_and_expenses.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage(this.workspace, {super.key});
  final StoreWorkspace workspace;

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

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      back: _saving ? null : () => Navigator.maybePop(context),
      child: ListView(
        children: [
          Text(t('Expenses', 'Mga gastos'), style: amount),
          gap,
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: corners,
              border: Border.all(color: const Color(0xffc6ddd5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t('Record expense', 'Magtala ng gastos'), style: strong),
                Text(
                  t(
                    'Date and time are recorded automatically. Notes are optional.',
                    'Awtomatikong naitatala ang petsa at oras. Opsyonal ang tala.',
                  ),
                  style: const TextStyle(
                    color: Color(0xff526b65),
                    fontSize: 12,
                  ),
                ),
                gap,
                TextField(
                  key: const ValueKey('expense-amount'),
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
                Text(
                  t('Category (required)', 'Kategorya (kailangan)'),
                  style: strong,
                ),
                gap,
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final cat in expenseCategories)
                      ChoiceChip(
                        key: ValueKey('expense-cat-$cat'),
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
                Text(t('Paid via', 'Binayaran gamit ang'), style: strong),
                gap,
                Wrap(
                  spacing: 6,
                  children: [
                    for (final m in const ['cash', 'gcash', 'maya'])
                      ChoiceChip(
                        key: ValueKey('expense-method-$m'),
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
                gap,
                TextField(
                  key: const ValueKey('expense-notes'),
                  controller: _notes,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: t('Notes (optional)', 'Tala (opsyonal)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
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
                  key: const ValueKey('save-expense'),
                  onPressed: _saving ? null : _save,
                  child: Text(t('Save Expense', 'I-save ang gastos')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(t('Recent expenses', 'Mga naitalang gastos'), style: strong),
          gap,
          FutureBuilder<List<ExpenseRecord>>(
            future: _historyFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? const [];
              if (items.isEmpty) {
                return Text(
                  t('No expenses recorded yet.', 'Wala pang naitalang gastos.'),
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
                          color: Colors.white,
                          borderRadius: corners,
                          border: Border.all(color: const Color(0xffc6ddd5)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '#${item.sequence} · ${item.category} (${item.method})',
                                    style: strong,
                                  ),
                                  Text(
                                    item.businessDate,
                                    style: const TextStyle(
                                      color: Color(0xff526b65),
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (item.notes != null) Text(item.notes!),
                                ],
                              ),
                            ),
                            MoneyText(
                              pesos(item.amount),
                              style: strong.copyWith(color: error),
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
