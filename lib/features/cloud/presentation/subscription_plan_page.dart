import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../core/money.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../application/billing_service.dart';
import '../application/cloud_gateway.dart';
import '../domain/backup_and_account.dart';
import '../domain/plan_entitlements.dart';
import 'cloud_backup_page.dart';

/// Dedicated subscription and plan management screen showing the store's
/// current plan, countdowns, Free vs. Premium comparison, server plan sync,
/// and Google Play / App Store billing readiness.
class SubscriptionPlanPage extends StatefulWidget {
  const SubscriptionPlanPage(
    this.workspace, {
    super.key,
    required this.gateway,
    this.billingService,
    this.clock,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final BillingService? billingService;
  final DateTime Function()? clock;

  @override
  State<SubscriptionPlanPage> createState() => _SubscriptionPlanPageState();
}

class _SubscriptionPlanPageState extends State<SubscriptionPlanPage> {
  BillingService get _billing => widget.billingService ?? appBillingService;
  AccountBinding? _account;
  PlanEntitlement? _entitlement;
  BillingProductInfo? _storeProduct;
  StreamSubscription<BillingPurchaseEvent>? _purchaseSub;
  bool _loading = true;
  bool _busy = false;
  String? _statusMessage;
  String? _error;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _purchaseSub = _billing.purchaseEvents.listen(_onPurchaseEvent);
    _load();
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final account = await widget.workspace.getAccountBinding();
      final entitlement = await widget.workspace.getPlanEntitlement();
      BillingProductInfo? product;
      try {
        product = await _billing.fetchMonthlyProduct();
      } catch (_) {
        product = null;
      }
      if (!mounted) return;
      setState(() {
        _account = account;
        _entitlement = entitlement;
        _storeProduct = product;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = Language.of(context)(
          'Could not load plan details. Please retry.',
          'Hindi mabasa ang detalye ng plano. Subukang muli.',
        );
      });
    }
  }

  Future<void> _startPlayPurchase() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final launched = await _billing.startMonthlyPurchase();
      if (!mounted) return;
      if (!launched) {
        setState(() => _busy = false);
        _showManageBillingDialog();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = t(
          'Could not start Play Store checkout. Please try again.',
          'Hindi mabuksan ang Play Store checkout. Subukang muli.',
        );
      });
    }
  }

  Future<void> _restorePlayPurchases() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await _billing.restorePurchases();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _statusMessage ??= t(
          'Checked Play Store for active subscriptions.',
          'Sinuri ang Play Store para sa aktibong subscription.',
        );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = t(
          'Could not restore purchases right now.',
          'Hindi ma-restore ang mga binili ngayon.',
        );
      });
    }
  }

  Future<void> _onPurchaseEvent(BillingPurchaseEvent event) async {
    if (!mounted) return;
    final t = Language.of(context);
    switch (event.status) {
      case BillingPurchaseStatus.pending:
        setState(() {
          _busy = true;
          _statusMessage = t(
            'Payment is pending confirmation from Google Play...',
            'Hinihintay ang kumpirmasyon ng bayad mula sa Google Play...',
          );
        });
        return;
      case BillingPurchaseStatus.canceled:
        setState(() {
          _busy = false;
          _statusMessage = t(
            'Subscription checkout was cancelled.',
            'Kinansela ang subscription checkout.',
          );
        });
        return;
      case BillingPurchaseStatus.error:
        setState(() {
          _busy = false;
          _error =
              event.errorMessage ??
              t(
                'Google Play billing could not complete the purchase.',
                'Hindi natapos ng Google Play billing ang pagbili.',
              );
        });
        return;
      case BillingPurchaseStatus.purchased:
      case BillingPurchaseStatus.restored:
        final acct = _account;
        final token = event.purchaseToken;
        if (acct == null || token == null || token.isEmpty) {
          setState(() {
            _busy = false;
            _error = t(
              'Sign in to your store account before verifying a purchase.',
              'Mag-sign in muna bago ma-verify ang subscription.',
            );
          });
          return;
        }
        setState(() {
          _busy = true;
          _error = null;
        });
        try {
          await widget.gateway.verifyPlayPurchase(
            ownerId: acct.ownerId,
            storeId: acct.storeId,
            productId: event.productId,
            purchaseToken: token,
          );
          final ent = await widget.workspace.syncPlanWithCloud(widget.gateway);
          await _billing.completePurchase(event);
          if (!mounted) return;
          setState(() {
            _entitlement = ent;
            _busy = false;
            _statusMessage = t(
              'Sari POS Premium is now active!',
              'Aktibo na ang Sari POS Premium!',
            );
          });
        } catch (_) {
          if (!mounted) return;
          setState(() {
            _busy = false;
            _error = t(
              'Purchase received, but server verification failed. Connect online and tap Restore Purchases.',
              'Natanggap ang bayad ngunit hindi pa na-verify sa server. Kumonekta online at pindutin ang Restore Purchases.',
            );
          });
        }
    }
  }

  String _formatDate(int utcMs) {
    final dt = DateTime.fromMillisecondsSinceEpoch(
      utcMs,
      isUtc: true,
    ).add(const Duration(hours: 8));
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _daysLabel(int days, String Function(String, String) t) => days == 1
      ? t('1 day left', '1 araw na lang')
      : t('$days days left', '$days araw na lang');

  String _planHeadline(
    PlanEntitlement ent,
    String Function(String, String) t,
  ) => switch (ent.status) {
    PlanStatus.setupIncomplete => t('Setup Incomplete', 'Hindi Pa Tapos'),
    PlanStatus.trialActive => t(
      '60-Day Free Trial',
      '60-Araw na Libreng Trial',
    ),
    PlanStatus.paidActive => t('Sari POS Premium', 'Sari POS Premium'),
    PlanStatus.trialGrace ||
    PlanStatus.paidGrace => t('Offline Grace Period', 'Offline Grace Period'),
    PlanStatus.trialExpired ||
    PlanStatus.paidExpired => t('Free Plan', 'Free Plan'),
  };

  String _tierBadge(PlanEntitlement ent, String Function(String, String) t) =>
      switch (ent.status) {
        PlanStatus.trialActive => t(
          'TRIAL · PREMIUM ACCESS',
          'TRIAL · PREMIUM',
        ),
        PlanStatus.paidActive => t('PREMIUM ACTIVE', 'AKTIBONG PREMIUM'),
        PlanStatus.trialGrace ||
        PlanStatus.paidGrace => t('GRACE · PREMIUM ACCESS', 'OFFLINE GRACE'),
        PlanStatus.setupIncomplete => t('SETUP NEEDED', 'KAILANGAN NG SETUP'),
        PlanStatus.trialExpired ||
        PlanStatus.paidExpired => t('FREE TIER', 'FREE PLAN'),
      };

  Future<void> _completeSetup() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      try {
        await widget.workspace.completeStoreSetup(gateway: widget.gateway);
      } catch (_) {
        await widget.workspace.completeStoreSetup();
      }
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Setup complete! Your 60-day free trial is now active.',
            'Tapos na ang setup! Aktibo na ang iyong 60-araw na libreng trial.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _syncPlan() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await widget.workspace.syncPlanWithCloud(widget.gateway);
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Plan status synced with cloud.',
            'Na-sync ang estado ng plano sa cloud.',
          );
        });
      }
    } on BackupConflict catch (c) {
      if (!mounted) return;
      setState(() {
        _error = c == BackupConflict.offlineUnavailable
            ? t(
                'Connect to the internet to refresh your plan status. Offline selling stays available.',
                'Kumonekta sa internet para i-refresh ang plano. Tuloy ang offline na benta.',
              )
            : t(
                'Could not verify plan right now. Please try again later.',
                'Hindi ma-verify ang plano ngayon. Subukang muli mamaya.',
              );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showManageBillingDialog() {
    final t = Language.of(context);
    final priceText =
        _storeProduct?.priceLabel ?? pesos(kPremiumMonthlyPriceCentavos);
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Manage Subscription', 'Pamahalaan ang Subscription')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t(
                  'Sari POS Premium ($priceText / month, indicative) will be billed securely through Google Play Subscriptions on Android and the Apple App Store on iOS.',
                  'Ang Sari POS Premium ($priceText / buwan, tantyang presyo) ay babayaran nang ligtas sa pamamagitan ng Google Play Subscriptions sa Android at Apple App Store sa iOS.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                t(
                  'In-app billing is not yet live during this launch period—no payment is charged today. Once Play Store / App Store billing is enabled, you will be able to upgrade, renew, or cancel anytime directly from your store account.',
                  'Hindi pa aktibo ang bayad sa loob ng app ngayon—walang sisingilin sa iyo. Kapag handa na ang Google Play / App Store billing, maaari kang mag-upgrade, mag-renew, o mag-cancel anumang oras.',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                t(
                  'Even if your trial ends without upgrading, all local sales, inventory, and utang records remain safe on the Free Plan.',
                  'Kahit matapos ang iyong trial nang hindi nag-upgrade, ligtas ang lahat ng benta, imbentaryo, at tala ng utang sa Free Plan.',
                ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const ValueKey('subscription-billing-dialog-close'),
            onPressed: () => Navigator.pop(dialog),
            child: Text(t('Got it', 'Naintindihan')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final ent = _entitlement;
    final now = _now;
    final priceText =
        _storeProduct?.priceLabel ?? pesos(kPremiumMonthlyPriceCentavos);

    return DemoPage(
      title: t('Subscription & Plan', 'Subscription at Plano'),
      activeTab: AppTab.settings,
      showBottomNav: false,
      back: _busy ? null : () => Navigator.maybePop(context),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 48),
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.dangerSoft,
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: c.danger,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  gap,
                ],
                if (_statusMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: corners,
                    ),
                    child: Text(_statusMessage!, style: context.strongStyle),
                  ),
                  gap,
                ],
                if (_account == null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: corners,
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t(
                            'Register to start your 60-day trial',
                            'Magrehistro para sa 60-araw na trial',
                          ),
                          style: context.strongStyle.copyWith(fontSize: 17),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          t(
                            'Create a store account once online to unlock your free 60-day Premium trial and cloud backup.',
                            'Gumawa ng store account online nang isang beses para sa libreng 60-araw na Premium trial at cloud backup.',
                          ),
                          style: TextStyle(color: c.textSecondary),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => CloudBackupPage(
                                  widget.workspace,
                                  gateway: widget.gateway,
                                ),
                              ),
                            );
                            if (mounted) _load();
                          },
                          child: Text(
                            t('Register Store Account', 'Magrehistro'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ] else if (ent != null) ...[
                  // 1. Current Plan Hero Card
                  _buildCurrentPlanCard(context, ent, now, t.call),
                  const SizedBox(height: 16),

                  // 2. Manage Subscription Card
                  _SectionHeader(
                    t('MANAGE SUBSCRIPTION', 'PAMAHALAAN ANG SUBSCRIPTION'),
                  ),
                  Container(
                    key: const ValueKey('subscription-manage-card'),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: corners,
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Expanded(
                              child: Text(
                                t('Sari POS Premium', 'Sari POS Premium'),
                                style: context.strongStyle.copyWith(
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            Text(
                              '$priceText / ${t('mo', 'buwan')}',
                              key: const ValueKey('subscription-price-label'),
                              style: context.strongStyle.copyWith(
                                color: c.primary,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _storeProduct != null
                              ? t(
                                  'Billed securely via Google Play Subscriptions · Cancel anytime',
                                  'Ligtas na bayad sa Google Play Subscriptions · Pwedeng kanselahin anumang oras',
                                )
                              : t(
                                  'Indicative price · Managed via Google Play / App Store billing (coming soon)',
                                  'Tantyang presyo · Sa pamamagitan ng Google Play / App Store billing (malapit na)',
                                ),
                          style: TextStyle(
                            color: c.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          key: const ValueKey(
                            'subscription-manage-billing-button',
                          ),
                          onPressed: _busy
                              ? null
                              : (_storeProduct != null &&
                                        ent.status != PlanStatus.paidActive
                                    ? _startPlayPurchase
                                    : _showManageBillingDialog),
                          icon: const Icon(Icons.credit_card_outlined),
                          label: Text(
                            ent.status == PlanStatus.paidActive
                                ? t(
                                    'Manage Subscription',
                                    'Pamahalaan ang Subscription',
                                  )
                                : (_storeProduct != null
                                      ? t(
                                          'Subscribe with Google Play',
                                          'Mag-subscribe gamit ang Google Play',
                                        )
                                      : t(
                                          'Upgrade / Manage Billing',
                                          'Mag-upgrade / Billing',
                                        )),
                          ),
                        ),
                        if (_storeProduct != null) ...[
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            key: const ValueKey(
                              'subscription-restore-purchases-button',
                            ),
                            onPressed: _busy ? null : _restorePlayPurchases,
                            icon: const Icon(Icons.restore_rounded),
                            label: Text(
                              t(
                                'Restore Play Purchases',
                                'I-restore ang Binili sa Play Store',
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          key: const ValueKey('subscription-sync-plan-button'),
                          onPressed: _busy ? null : _syncPlan,
                          icon: const Icon(Icons.sync),
                          label: Text(
                            t('Sync Plan Status', 'I-sync ang Estado ng Plano'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 3. Free vs. Premium Comparison Card
                _SectionHeader(t('COMPARE PLANS', 'PAGHAHAMBING NG PLANO')),
                _buildComparisonCard(context, ent, t.call),
                const SizedBox(height: 16),

                // 4. Offline Grace & Downgrade Guarantee
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.infoSoft,
                    borderRadius: corners,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(
                          'What happens when your trial or Premium ends?',
                          'Ano ang mangyayari kapag natapos ang trial o Premium?',
                        ),
                        style: context.strongStyle.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t(
                          '• Offline Grace: If your plan expires while offline, Premium access continues for up to 7 days until you reconnect.\n'
                              '• Recovery Window: After a paid plan ends, older 30-day recovery points stay restorable for 30 days.\n'
                              '• No Data Loss: Daily selling, products, utang balances, and manual cloud backup stay free forever.',
                          '• Offline Grace: Kapag nag-expire nang offline, tuloy ang Premium hanggang 7 araw habang walang internet.\n'
                              '• Recovery Window: Pagkatapos ng paid plan, mababawi pa rin ang lumang 30-araw na backup sa loob ng 30 araw.\n'
                              '• Walang Mawawalang Datos: Libre pa rin ang araw-araw na benta, produkto, utang, at manual backup.',
                        ),
                        style: const TextStyle(fontSize: 13, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildCurrentPlanCard(
    BuildContext context,
    PlanEntitlement ent,
    DateTime now,
    String Function(String, String) t,
  ) {
    final c = context.colors;
    final daysLeft = ent.remainingDays(now);
    final graceLeft = ent.graceRemainingDays(now);
    final transitionLeft = ent.backupTransitionRemainingDays(now);
    final isHighlighted = ent.isPremium;

    return Container(
      key: const ValueKey('subscription-current-plan-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? c.primary : c.surface,
        borderRadius: corners,
        border: isHighlighted ? null : Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? c.onPrimary.withValues(alpha: 0.18)
                  : c.primarySoft,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _tierBadge(ent, t),
              style: TextStyle(
                color: isHighlighted ? c.onPrimary : c.primaryStrong,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _planHeadline(ent, t),
            style: TextStyle(
              color: isHighlighted ? c.onPrimary : c.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          if (ent.status == PlanStatus.trialActive &&
              ent.activeExpiresAt != null) ...[
            Text(
              '${_daysLabel(daysLeft, t)} · ${t('Ends', 'Hanggang')} ${_formatDate(ent.activeExpiresAt!)}',
              style: TextStyle(
                color: c.onPrimary.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value:
                    ((kTrialDuration.inDays - daysLeft) / kTrialDuration.inDays)
                        .clamp(0.0, 1.0),
                minHeight: 8,
                backgroundColor: c.onPrimary.withValues(alpha: 0.25),
                valueColor: AlwaysStoppedAnimation<Color>(c.onPrimary),
              ),
            ),
          ] else if (ent.status == PlanStatus.paidActive &&
              ent.activeExpiresAt != null) ...[
            Text(
              '${_daysLabel(daysLeft, t)} · ${t('Valid until', 'Hanggang')} ${_formatDate(ent.activeExpiresAt!)}',
              style: TextStyle(
                color: c.onPrimary.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else if (ent.inOfflineGrace) ...[
            Text(
              '${_daysLabel(graceLeft, t)} · ${t('Connect to internet to verify your plan.', 'Kumonekta sa internet para ma-verify ang plano.')}',
              style: TextStyle(
                color: c.onPrimary.withValues(alpha: 0.9),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ] else if (ent.status == PlanStatus.setupIncomplete) ...[
            Text(
              t(
                'Complete store setup to activate your free 60-day Premium trial.',
                'Tapusin ang setup ng tindahan para magsimula ang 60-araw na libreng trial.',
              ),
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const ValueKey('subscription-complete-setup'),
              onPressed: _busy ? null : _completeSetup,
              child: Text(
                t(
                  'Complete Setup & Start 60-Day Trial',
                  'Tapusin ang Setup (60-Araw Trial)',
                ),
              ),
            ),
          ] else ...[
            Text(
              t(
                'Unlimited daily selling, utang tracking, and manual cloud backup are active.',
                'Aktibo ang walang limit na benta, utang tracking, at manual cloud backup.',
              ),
              style: TextStyle(color: c.textSecondary, fontSize: 14),
            ),
            if (ent.canRestoreOlderBackups && transitionLeft > 0) ...[
              const SizedBox(height: 8),
              Text(
                t(
                  '${_daysLabel(transitionLeft, t)} to restore older 30-day Premium backups.',
                  '${_daysLabel(transitionLeft, t)} para mag-restore ng lumang 30-araw na backup.',
                ),
                style: TextStyle(
                  color: c.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildComparisonCard(
    BuildContext context,
    PlanEntitlement? ent,
    String Function(String, String) t,
  ) {
    final c = context.colors;
    final isPremium = ent?.isPremium ?? false;
    final rows = [
      (
        feature: t('Daily sales, products & utang', 'Benta, produkto at utang'),
        free: t('Unlimited', 'Walang limit'),
        premium: t('Unlimited', 'Walang limit'),
      ),
      (
        feature: t('Offline checkout & drawer', 'Offline POS at kaha'),
        free: t('Included', 'Kasama'),
        premium: t('Included', 'Kasama'),
      ),
      (
        feature: t('Cloud backup', 'Cloud backup'),
        free: t('Manual', 'Manual'),
        premium: t('Auto + manual', 'Auto + manual'),
      ),
      (
        feature: t('Cloud recovery history', 'Backup history'),
        free: t('Latest only', 'Huli lang'),
        premium: t('30 daily points', '30 araw'),
      ),
      (
        feature: t('Reports & PDF/CSV', 'Reports at PDF/CSV'),
        free: t('2 months', '2 buwan'),
        premium: t('All-time', 'Lahat ng petsa'),
      ),
      (
        feature: t(
          'Sales & product analytics',
          'Analytics ng benta at paninda',
        ),
        free: '—',
        premium: t('Included', 'Kasama'),
      ),
    ];

    return Container(
      key: const ValueKey('subscription-plan-comparison'),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: corners,
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: c.primarySoft,
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    t('Feature', 'Tampok'),
                    style: context.strongStyle.copyWith(fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    !isPremium && ent != null
                        ? '${t('Free', 'Free')} ✓'
                        : t('Free', 'Free'),
                    textAlign: TextAlign.center,
                    style: context.strongStyle.copyWith(fontSize: 13),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    isPremium
                        ? '${t('Premium', 'Premium')} ✓'
                        : t('Premium', 'Premium'),
                    textAlign: TextAlign.center,
                    style: context.strongStyle.copyWith(
                      fontSize: 13,
                      color: c.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].feature,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      rows[i].free,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: c.textSecondary, fontSize: 12),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      rows[i].premium,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: c.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 6),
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
}
