import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../features/checkout/application/sale_store.dart';
import 'database.dart';
import 'local_sales.dart';

SaleStore openStore() => LocalSales(
  StoreDatabase(
    LazyDatabase(() async {
      final directory = await getApplicationSupportDirectory();
      return NativeDatabase.createInBackground(
        File(path.join(directory.path, 'sari_pos.sqlite')),
        setup: (rawDb) {
          rawDb.execute('PRAGMA journal_mode = WAL;');
          rawDb.execute('PRAGMA busy_timeout = 5000;');
        },
      );
    }),
    seedDemoData: false,
  ),
);
