import '../domain/sale.dart';

typedef SavedReceipt = ({
  String id,
  int sequence,
  int total,
  int received,
  int change,
});

enum SaleConflict {
  changedProduct,
  insufficientStock,
  creditLimitExceeded,
  reusedId,
}

abstract interface class SaleStore {
  Future<SavedReceipt?> latest();
  Future<SavedReceipt> save(String id, Sale sale);
  Future<void> close();
}
