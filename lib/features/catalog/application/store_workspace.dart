import '../../analytics/domain/analytics.dart';
import '../../checkout/domain/sale.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../cloud/domain/plan_entitlements.dart';
import '../../customers/domain/customer.dart';
import '../../dashboard/domain/daily_summary.dart';
import '../../history/domain/corrections_and_history.dart';
import '../../history/domain/phase3_extensions.dart';
import '../../money/domain/cash_and_expenses.dart';
import '../../reports/domain/reports.dart';
import '../../security/domain/owner_lock.dart';
import '../domain/inventory_cost.dart';
import '../domain/product.dart';
import '../domain/product_category.dart';
import '../domain/stock_adjustment.dart';

abstract interface class StoreWorkspace {
  Future<List<StoreProduct>> listProducts({bool includeArchived = false});
  Future<List<ProductCategorySummary>> listProductCategories();
  Future<void> addProductCategory(String name, {String? colorKey});
  Future<void> renameProductCategory(
    String oldName,
    String newName, {
    String? colorKey,
  });
  Future<int> deleteProductCategory(String name);
  Future<StoreProduct> addProduct(NewProductInput input);
  Future<StoreProduct> updateProduct(
    String productId,
    UpdateProductInput input,
  );
  Future<void> deleteProduct(String productId);
  Future<void> archiveProduct(String productId);
  Future<void> restoreProduct(String productId);
  Future<ProductUnit> addProductUnit(String productId, NewPackUnitInput input);
  Future<void> updateUnitPrice(String unitId, int newPrice);
  Future<List<CostIncreaseWarning>> previewPurchase(PurchaseDraft draft);
  Future<SavedPurchase> recordPurchase(
    PurchaseDraft draft, {
    Map<String, int> priceUpdates = const {},
  });
  Future<List<ShortageItem>> checkShortages(Sale sale);
  Future<StockAdjustmentRecord> recordStockAdjustment(
    StockAdjustmentInput input,
  );
  Future<List<StockAdjustmentRecord>> listStockAdjustments({String? productId});
  Future<List<CustomerAccount>> listCustomers({bool includeArchived = false});
  Future<CustomerAccount> addCustomer(NewCustomerInput input);
  Future<void> deleteCustomer(String customerId);
  Future<void> archiveCustomer(String customerId);
  Future<void> restoreCustomer(String customerId);
  Future<List<DebtActivityRecord>> listCustomerActivity(String customerId);
  Future<DebtActivityRecord> recordOpeningBalance(OpeningBalanceInput input);
  Future<DebtActivityRecord> recordDebtCorrection(DebtCorrectionInput input);
  Future<SavedRepayment> recordRepayment(RepaymentInput input);
  Future<DebtActivityRecord> reverseRepayment(RepaymentReversalInput input);
  Future<List<DigitalRefundRecord>> listDigitalRefunds({String? customerId});
  Future<void> settleDigitalRefund(DigitalRefundSettlementInput input);
  Future<CreditLimitCheck?> checkCreditLimit(Sale sale);
  Future<ExpenseRecord> recordExpense(ExpenseInput input);
  Future<void> correctExpense(ExpenseCorrectionInput input);
  Future<List<ExpenseRecord>> listExpenses();
  Future<DayCountRecord> setOpeningCash(int amount);
  Future<DayCountRecord> setClosingCash(int amount);
  Future<OwnerMoveRecord> recordOwnerCashMove(OwnerCashMoveInput input);
  Future<OwnerMoveRecord> recordPersonalConsumption(
    PersonalConsumptionInput input,
  );
  Future<List<OwnerMoveRecord>> listOwnerMoves();
  Future<StoreReport> buildReport(
    ReportDateRange range, {
    bool isPremium = false,
  });
  Future<StoreAnalytics> buildAnalytics(
    ReportDateRange range, {
    bool isPremium = false,
  });
  Future<OwnerLockConfig> getOwnerLockConfig();
  Future<void> saveOwnerLockConfig(OwnerLockConfig config);
  Future<SaleDetailRecord?> getSaleDetail(String saleId);
  Future<void> voidSale(VoidSaleInput input);
  Future<SavedReturn> returnSale(ReturnSaleInput input);
  Future<List<UnknownCostPartItem>> listUnknownCostParts();
  Future<int> applyCostRevision(CostRevisionInput input);
  Future<List<FinancialHistoryEntry>> listFinancialHistory();
  Future<AccountBinding?> getAccountBinding();
  Future<AccountBinding> registerOnlineAccount({
    required CloudGateway gateway,
    required String email,
    required String storeName,
    String ownerName = '',
    String? password,
    bool completeSetup = true,
    bool rejectExisting = false,
  });
  Future<({AccountBinding binding, bool restoredBackup})> signInOnlineAccount({
    required CloudGateway gateway,
    required String email,
    String? password,
    bool autoRestoreLatest = true,
  });
  Future<void> signOutAccount({CloudGateway? gateway});
  Future<void> deleteAccount({required CloudGateway gateway});
  Future<PlanEntitlement> completeStoreSetup({
    CloudGateway? gateway,
    String? ownerName,
    String? storeName,
  });
  Future<AccountBinding> updateStoreProfile({
    required String storeName,
    String? ownerName,
    CloudGateway? gateway,
  });
  Future<AccountBinding> updateUserProfile({
    required String ownerName,
    CloudGateway? gateway,
  });
  Future<PlanEntitlement> getPlanEntitlement({bool isOnline = false});
  Future<PlanEntitlement> syncPlanWithCloud(CloudGateway gateway);
  Future<PlanEntitlement> applyPaidSubscription({
    required DateTime paidExpiresAt,
    CloudGateway? gateway,
  });
  Future<RecoveryState> getRecoveryState();
  Future<CloudBackupMeta> backupNow(CloudGateway gateway);
  Future<CloudBackupMeta?> autoSyncIfEligible(
    CloudGateway gateway, {
    bool recordDailyPoint = false,
  });
  Future<List<CloudBackupMeta>> listCloudBackups(CloudGateway gateway);
  Future<void> restoreFromCloud({
    required CloudGateway gateway,
    required String email,
    String? password,
    String? versionId,
  });
  Future<void> restoreFromPayload(
    String rawPayload, {
    required String expectedOwnerId,
  });
  Future<DailySummary> dailySummary();
}
