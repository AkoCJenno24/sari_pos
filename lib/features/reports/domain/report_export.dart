import 'dart:convert';
import 'dart:typed_data';

import '../../../core/money.dart';
import 'reports.dart';

String _csvCell(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

String _csvRow(List<String> cells) => cells.map(_csvCell).join(',');

String _php(int cents) => 'PHP ${decimalAmount(cents)}';

/// Generates an offline RFC-4180 CSV report containing all 8 MVP report
/// sections, date boundaries, and any incomplete-cost warning.
String generateReportCsv(StoreReport r) {
  final lines = <String>[
    _csvRow(['Section', 'Item', 'Metric', 'Value']),
    _csvRow(['Meta', 'Report', 'Start Date', r.range.effectiveStart]),
    _csvRow(['Meta', 'Report', 'End Date', r.range.effectiveEnd]),
    if (r.range.clampedByFreePlan)
      _csvRow([
        'Meta',
        'Plan Notice',
        'Free Plan Cutoff',
        'Limited to ${r.range.cutoffDate} onwards',
      ]),
    // 1. Sales & 2. Profit and Loss
    _csvRow(['Sales', 'Total Transactions', 'Count', '${r.saleCount}']),
    _csvRow(['Sales', 'Gross Sales', 'Amount', _php(r.salesTotal)]),
    _csvRow(['Profit & Loss', 'Known COGS', 'Amount', _php(r.knownCogs)]),
    _csvRow([
      'Profit & Loss',
      'Known Gross Profit',
      'Amount',
      _php(r.knownGrossProfit),
    ]),
    if (r.hasMissingCosts)
      _csvRow([
        'Profit & Loss',
        'WARNING: Incomplete Cost Data',
        'Sales Missing Costs',
        _php(r.unknownCostSales),
      ]),
    _csvRow([
      'Profit & Loss',
      'Operating Expenses',
      'Amount',
      _php(r.expensesTotal),
    ]),
    _csvRow([
      'Profit & Loss',
      'Inventory Losses',
      'Amount',
      _php(r.inventoryLosses),
    ]),
    _csvRow([
      'Profit & Loss',
      'Operating Profit',
      'Amount',
      _php(r.operatingProfit),
    ]),
    // 3. Payment Breakdown
    _csvRow(['Payments', 'Cash Sales', 'Amount', _php(r.cashSales)]),
    _csvRow(['Payments', 'GCash Sales', 'Amount', _php(r.gcashSales)]),
    _csvRow(['Payments', 'Maya Sales', 'Amount', _php(r.mayaSales)]),
    _csvRow(['Payments', 'New Utang Sales', 'Amount', _php(r.newUtangSales)]),
    _csvRow([
      'Payments',
      'Later Utang Collections (Cash)',
      'Amount',
      _php(r.cashRepaymentsNet),
    ]),
    _csvRow([
      'Payments',
      'Later Utang Collections (Digital)',
      'Amount',
      _php(r.digitalRepaymentsNet),
    ]),
    // 4. Expenses by Category
    for (final cat in r.expensesByCategory)
      _csvRow([
        'Expenses by Category',
        cat.category,
        '${cat.count} entries (Cash ${_php(cat.cashTotal)} / Digital ${_php(cat.digitalTotal)})',
        _php(cat.total),
      ]),
    // 5. Utang
    _csvRow([
      'Utang',
      'Total Outstanding Utang',
      'Balance',
      _php(r.currentTotalUtang),
    ]),
    for (final c in r.customerBalances)
      _csvRow(['Utang', c.nickname, 'Balance', _php(c.balance)]),
    // 6. Cash Movement
    _csvRow(['Cash Movement', 'Cash Sales', 'Amount', _php(r.cashSales)]),
    _csvRow([
      'Cash Movement',
      'Cash Repayments (Net)',
      'Amount',
      _php(r.cashRepaymentsNet),
    ]),
    _csvRow([
      'Cash Movement',
      'Owner Capital Added',
      'Amount',
      _php(r.ownerCapitalIn),
    ]),
    _csvRow([
      'Cash Movement',
      'Cash Stock Purchases',
      'Amount',
      _php(-r.cashPurchases),
    ]),
    _csvRow([
      'Cash Movement',
      'Cash Expenses',
      'Amount',
      _php(-r.cashExpenses),
    ]),
    _csvRow([
      'Cash Movement',
      'Owner Cash Withdrawals',
      'Amount',
      _php(-r.ownerCashWithdrawals),
    ]),
    _csvRow([
      'Cash Movement',
      'Net Cash Movement',
      'Amount',
      _php(r.netCashMovement),
    ]),
    if (r.openingCash != null)
      _csvRow([
        'Cash Movement',
        'Opening Cash',
        'Amount',
        _php(r.openingCash!),
      ]),
    if (r.expectedCash != null)
      _csvRow([
        'Cash Movement',
        'Expected Drawer Cash',
        'Amount',
        _php(r.expectedCash!),
      ]),
    if (r.withdrawalInKind > 0)
      _csvRow([
        'Owner Movements',
        'Withdrawal in Kind (At Cost)',
        'Amount',
        _php(r.withdrawalInKind),
      ]),
    // 7. Product Sales
    for (final p in r.productSales)
      _csvRow([
        'Product Sales',
        p.productName,
        '${p.piecesSold} pcs',
        _php(p.revenue),
      ]),
    // 8. Inventory
    for (final inv in r.inventory)
      _csvRow([
        'Inventory',
        inv.productName,
        '${inv.available} pcs${inv.isLowStock ? ' (LOW STOCK)' : ''}',
        inv.inventoryValue != null ? _php(inv.inventoryValue!) : 'Unknown cost',
      ]),
  ];
  return '${lines.join('\r\n')}\r\n';
}

String _pdfEscape(String s) {
  final ascii = s.replaceAll('₱', 'PHP ').replaceAll('·', '-');
  return ascii
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
}

/// Generates a valid offline PDF 1.4 document with standard Helvetica Type1
/// font containing all 8 report summaries, dates, totals, and missing-cost
/// warnings (if any).
Uint8List generateReportPdfBytes(StoreReport r) {
  final textLines = <String>[
    'Sari POS Report (${r.range.effectiveStart} to ${r.range.effectiveEnd})',
    if (r.range.clampedByFreePlan)
      'Free plan window: data included from ${r.range.cutoffDate} onwards.',
    '------------------------------------------------------------',
    '1. SALES & 2. PROFIT AND LOSS',
    'Sales count: ${r.saleCount}   Gross sales: ${_php(r.salesTotal)}',
    'Known COGS: ${_php(r.knownCogs)}   Known gross profit: ${_php(r.knownGrossProfit)}',
    if (r.hasMissingCosts)
      'WARNING: Missing cost on ${_php(r.unknownCostSales)} of sales (profit incomplete).',
    'Expenses: ${_php(r.expensesTotal)}   Inventory losses: ${_php(r.inventoryLosses)}',
    'Operating profit: ${_php(r.operatingProfit)}',
    '------------------------------------------------------------',
    '3. PAYMENT BREAKDOWN',
    'Cash sales: ${_php(r.cashSales)}   GCash: ${_php(r.gcashSales)}   Maya: ${_php(r.mayaSales)}',
    'New utang on sales: ${_php(r.newUtangSales)}',
    'Later utang collections: Cash ${_php(r.cashRepaymentsNet)} / Digital ${_php(r.digitalRepaymentsNet)}',
    '------------------------------------------------------------',
    '4. EXPENSES BY CATEGORY',
    if (r.expensesByCategory.isEmpty)
      'No expenses in this period.'
    else
      for (final c in r.expensesByCategory)
        '- ${c.category}: ${_php(c.total)} (${c.count} entries)',
    '------------------------------------------------------------',
    '5. UTANG SUMMARY',
    'Total outstanding utang: ${_php(r.currentTotalUtang)}',
    for (final c in r.customerBalances.take(10))
      '- ${c.nickname}: ${_php(c.balance)}',
    '------------------------------------------------------------',
    '6. CASH MOVEMENT',
    'Net cash movement: ${_php(r.netCashMovement)}',
    if (r.openingCash != null)
      'Opening cash: ${_php(r.openingCash!)}   Expected drawer: ${_php(r.expectedCash!)}'
    else
      'Opening cash skipped (movement only).',
    '------------------------------------------------------------',
    '7. PRODUCT SALES',
    if (r.productSales.isEmpty)
      'No product sales in this period.'
    else
      for (final p in r.productSales.take(12))
        '- ${p.productName}: ${p.piecesSold} pcs  (${_php(p.revenue)})',
    '------------------------------------------------------------',
    '8. INVENTORY',
    'Known inventory value: ${_php(r.totalKnownInventoryValue)}   Low-stock items: ${r.lowStockCount}',
    for (final inv in r.inventory.take(12))
      '- ${inv.productName}: ${inv.available} pcs${inv.isLowStock ? ' [LOW]' : ''}',
  ];

  // Build PDF content stream (paginated at 48 lines per page).
  const linesPerPage = 48;
  final pages = <List<String>>[];
  for (var i = 0; i < textLines.length; i += linesPerPage) {
    pages.add(
      textLines.sublist(
        i,
        i + linesPerPage > textLines.length
            ? textLines.length
            : i + linesPerPage,
      ),
    );
  }
  if (pages.isEmpty) pages.add(['Sari POS Report']);

  // Objects:
  // 1: Catalog, 2: Pages, 3: Font (Helvetica)
  // For each page i: (4 + i*2) = Page, (5 + i*2) = Content stream
  final objects = <String>[];
  final pageRefs = <String>[];
  for (var i = 0; i < pages.length; i++) {
    pageRefs.add('${4 + i * 2} 0 R');
  }
  objects.add('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');
  objects.add(
    '2 0 obj\n<< /Type /Pages /Kids [${pageRefs.join(' ')}] /Count ${pages.length} >>\nendobj\n',
  );
  objects.add(
    '3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n',
  );

  for (var i = 0; i < pages.length; i++) {
    final pageObjNum = 4 + i * 2;
    final contentObjNum = 5 + i * 2;
    final buf = StringBuffer()
      ..writeln('BT')
      ..writeln('/F1 10 Tf')
      ..writeln('40 760 Td')
      ..writeln('14 TL');
    for (final line in pages[i]) {
      buf.writeln('(${_pdfEscape(line)}) Tj T*');
    }
    buf.writeln('ET');
    final stream = buf.toString();
    final streamBytes = latin1.encode(stream);
    objects.add(
      '$pageObjNum 0 obj\n'
      '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] '
      '/Resources << /Font << /F1 3 0 R >> >> /Contents $contentObjNum 0 R >>\n'
      'endobj\n',
    );
    objects.add(
      '$contentObjNum 0 obj\n'
      '<< /Length ${streamBytes.length} >>\n'
      'stream\n$stream'
      'endstream\nendobj\n',
    );
  }

  final out = BytesBuilder();
  out.add(latin1.encode('%PDF-1.4\n'));
  final offsets = <int>[0];
  for (final obj in objects) {
    offsets.add(out.length);
    out.add(latin1.encode(obj));
  }
  final xrefOffset = out.length;
  out.add(latin1.encode('xref\n0 ${objects.length + 1}\n'));
  out.add(latin1.encode('0000000000 65535 f \n'));
  for (var i = 1; i < offsets.length; i++) {
    out.add(
      latin1.encode('${offsets[i].toString().padLeft(10, '0')} 00000 n \n'),
    );
  }
  out.add(
    latin1.encode(
      'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    ),
  );
  return out.toBytes();
}
