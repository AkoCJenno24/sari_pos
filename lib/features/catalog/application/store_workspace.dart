import '../../dashboard/domain/daily_summary.dart';
import '../domain/product.dart';

abstract interface class StoreWorkspace {
  Future<List<StoreProduct>> listProducts();
  Future<StoreProduct> addProduct(NewProductInput input);
  Future<DailySummary> dailySummary();
}
