import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../catalog/presentation/categories_page.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../cloud/domain/plan_entitlements.dart';
import '../../cloud/presentation/cloud_backup_page.dart';
import '../../cloud/presentation/subscription_plan_page.dart';
import '../../security/domain/owner_lock.dart';
import '../../security/presentation/owner_lock_page.dart';
import 'user_profile_page.dart';

/// Tailored app settings screen grouping Store & Cloud, Security, Preferences,
/// and About info for Philippine sari-sari store owners.
class SettingsPage extends StatefulWidget {
  const SettingsPage(
    this.workspace, {
    super.key,
    required this.gateway,
    required this.biometric,
    this.onLockNow,
    this.onSignedOut,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final BiometricAuthenticator biometric;
  final VoidCallback? onLockNow;
  final VoidCallback? onSignedOut;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AccountBinding? _account;
  PlanEntitlement? _entitlement;
  RecoveryState _recovery = const RecoveryState();
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);
  int _categoryCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final account = await widget.workspace.getAccountBinding();
    final entitlement = await widget.workspace.getPlanEntitlement();
    final recovery = await widget.workspace.getRecoveryState();
    final lockConfig = await widget.workspace.getOwnerLockConfig();
    final categories = await widget.workspace.listProductCategories();
    if (!mounted) return;
    setState(() {
      _account = account;
      _entitlement = entitlement;
      _recovery = recovery;
      _lockConfig = lockConfig;
      _categoryCount = categories.length;
      _loading = false;
    });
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

  String _backupStatusLabel(String Function(String, String) t) {
    if (_account == null) {
      return t(
        'Register once online to enable backup & restore',
        'Magrehistro online para sa backup at restore',
      );
    }
    final last = _recovery.lastSuccessAt != null
        ? _formatDate(_recovery.lastSuccessAt!)
        : null;
    if (_recovery.hasPendingChanges) {
      return last != null
          ? t(
              '${_recovery.pendingCount} pending change(s) · Last: $last',
              '${_recovery.pendingCount} hindi pa naka-backup · Huli: $last',
            )
          : t(
              '${_recovery.pendingCount} pending change(s) · Not backed up yet',
              '${_recovery.pendingCount} hindi pa naka-backup · Wala pang backup',
            );
    }
    if (last != null) {
      return t(
        'Up to date · Last backup: $last',
        'Updated · Huling backup: $last',
      );
    }
    return t(
      'Ready · Tap to back up or restore store data',
      'Handa · Pindutin para mag-backup o mag-restore',
    );
  }

  String _planSummary(PlanEntitlement? ent, String Function(String, String) t) {
    if (ent == null) return t('Not registered', 'Hindi pa nakarehistro');
    final now = DateTime.now();
    return switch (ent.status) {
      PlanStatus.setupIncomplete => t('Setup incomplete', 'Hindi pa tapos'),
      PlanStatus.trialActive => t(
        '60-day trial · ${ent.remainingDays(now)}d left',
        '60-araw trial · ${ent.remainingDays(now)} araw pa',
      ),
      PlanStatus.trialGrace || PlanStatus.paidGrace => t(
        'Offline grace · ${ent.graceRemainingDays(now)}d left',
        'Offline grace · ${ent.graceRemainingDays(now)} araw pa',
      ),
      PlanStatus.paidActive => t(
        'Premium active · ${ent.remainingDays(now)}d left',
        'Aktibong Premium · ${ent.remainingDays(now)} araw pa',
      ),
      PlanStatus.trialExpired ||
      PlanStatus.paidExpired => t('Free plan', 'Free plan'),
    };
  }

  Future<void> _editStoreName() async {
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (_account == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Register your store account first to edit store profile.',
              'Magrehistro muna ng account bago i-edit ang pangalan ng tindahan.',
            ),
          ),
        ),
      );
      return;
    }
    var draftName = _account!.storeName;
    final saved = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Store Profile', 'Profile ng Tindahan')),
        content: TextFormField(
          key: const ValueKey('settings-store-name-input'),
          initialValue: draftName,
          autofocus: true,
          onChanged: (v) => draftName = v,
          decoration: InputDecoration(
            labelText: t('Store Name', 'Pangalan ng Tindahan'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('settings-store-name-save'),
            style: dialogConfirmButtonStyle(context),
            onPressed: () => Navigator.pop(dialog, draftName.trim()),
            child: Text(t('Save', 'I-save')),
          ),
        ],
      ),
    );
    if (saved == null || saved.isEmpty || !mounted) return;
    try {
      await widget.workspace.updateStoreProfile(
        storeName: saved,
        gateway: widget.gateway,
      );
    } catch (_) {
      // Offline fallback: update local store profile without blocking.
      await widget.workspace.updateStoreProfile(storeName: saved);
    }
    if (!mounted) return;
    await _load();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          t('Store profile updated.', 'Na-update ang profile ng tindahan.'),
        ),
      ),
    );
  }

  void _showLegalDialog({required String title, required String body}) {
    final t = Language.of(context);
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          FilledButton(
            style: dialogConfirmButtonStyle(dialog),
            onPressed: () => Navigator.pop(dialog),
            child: Text(t('Close', 'Isara')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final themeMode = AppThemeMode.maybeOf(context);
    return DemoPage(
      title: t('Settings', 'Mga Setting'),
      activeTab: AppTab.settings,
      maxContentWidth: 640,
      back: () => Navigator.maybePop(context),
      child: _loading
          ? const SariLoadingView()
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 60),
              children: [
                MergeSemantics(
                  child: Container(
                    key: const ValueKey('settings-status-summary'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: corners,
                      border: Border.all(color: c.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t('Current Status', 'Kasalukuyang Status'),
                          style: context.strongStyle.copyWith(fontSize: 15),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _StatusPill(
                              icon: Icons.workspace_premium_outlined,
                              label: _planSummary(_entitlement, t.call),
                              bg: c.primarySoft,
                              fg: c.primaryStrong,
                            ),
                            _StatusPill(
                              icon: _recovery.hasPendingChanges
                                  ? Icons.cloud_upload_outlined
                                  : Icons.cloud_done_outlined,
                              label: _account == null
                                  ? t('Backup off', 'Walang backup')
                                  : (_recovery.hasPendingChanges
                                        ? t(
                                            '${_recovery.pendingCount} pending',
                                            '${_recovery.pendingCount} nakabinbin',
                                          )
                                        : t('Backed up', 'Naka-backup')),
                              bg: _recovery.hasPendingChanges
                                  ? c.warningSoft
                                  : c.elevatedSurface,
                              fg: _recovery.hasPendingChanges
                                  ? c.warning
                                  : c.textSecondary,
                            ),
                            _StatusPill(
                              icon: _lockConfig.enabled
                                  ? Icons.lock_outline
                                  : Icons.lock_open_outlined,
                              label: _lockConfig.enabled
                                  ? t('Lock ON', 'Lock ON')
                                  : t('Lock OFF', 'Lock OFF'),
                              bg: _lockConfig.enabled
                                  ? c.primarySoft
                                  : c.elevatedSurface,
                              fg: _lockConfig.enabled
                                  ? c.primaryStrong
                                  : c.textSecondary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Section 1: Account & Profile
                _SectionHeader(t('ACCOUNT & PROFILE', 'ACCOUNT AT PROFILE')),
                _SettingsCard(
                  children: [
                    ListTile(
                      key: const ValueKey('settings-user-profile'),
                      leading: Icon(Icons.person_outline, color: c.primary),
                      title: Text(
                        t('User Profile', 'Profile ng May-ari'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _account != null
                            ? [
                                if (_account!.ownerName.isNotEmpty)
                                  _account!.ownerName,
                                _account!.email,
                              ].join(' · ')
                            : t('Not signed in yet', 'Hindi pa naka-sign in'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => UserProfilePage(
                              widget.workspace,
                              gateway: widget.gateway,
                              onSignedOut: widget.onSignedOut,
                            ),
                          ),
                        );
                        if (mounted) _load();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('settings-subscription-plan'),
                      leading: Icon(
                        Icons.workspace_premium_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Subscription & Plan', 'Subscription at Plano'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _account != null
                            ? _planSummary(_entitlement, t.call)
                            : t(
                                'Free plan & 60-day trial details',
                                'Detalye ng Free plan at 60-araw trial',
                              ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => SubscriptionPlanPage(
                              widget.workspace,
                              gateway: widget.gateway,
                            ),
                          ),
                        );
                        if (mounted) _load();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Section 2: Store & Cloud
                _SectionHeader(t('STORE & CLOUD', 'TINDAHAN AT CLOUD')),
                _SettingsCard(
                  children: [
                    ListTile(
                      key: const ValueKey('settings-store-profile'),
                      leading: Icon(
                        Icons.storefront_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Store Profile', 'Profile ng Tindahan'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _account != null
                            ? _account!.storeName
                            : t(
                                'Not set yet · register account below',
                                'Hindi pa nakatakda · magrehistro sa ibaba',
                              ),
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: _editStoreName,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('settings-product-categories'),
                      leading: Icon(Icons.label_outline, color: c.primary),
                      title: Text(
                        t('Product Categories', 'Mga Kategorya'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _categoryCount == 0
                            ? t(
                                'Add or organize product categories',
                                'Magdagdag o ayusin ang mga kategorya',
                              )
                            : t(
                                '$_categoryCount ${_categoryCount == 1 ? 'category' : 'categories'}',
                                '$_categoryCount kategorya',
                              ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await Navigator.push<bool>(
                          context,
                          MaterialPageRoute<bool>(
                            builder: (_) => CategoriesPage(widget.workspace),
                          ),
                        );
                        if (mounted) _load();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('shortcut-backup'),
                      leading: Icon(
                        Icons.cloud_done_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Cloud Backup & Restore', 'Cloud Backup at Restore'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _backupStatusLabel(t.call),
                        key: const ValueKey('settings-backup-status'),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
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
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Section 2: Security
                _SectionHeader(t('SECURITY', 'SEGURIDAD')),
                _SettingsCard(
                  children: [
                    ListTile(
                      key: const ValueKey('shortcut-lock'),
                      leading: Icon(Icons.lock_outline, color: c.primary),
                      title: Text(
                        t(
                          'Owner Lock (PIN & Biometrics)',
                          'Owner Lock (PIN at Biometrics)',
                        ),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _lockConfig.enabled
                            ? (_lockConfig.biometricEnabled
                                  ? t(
                                      'PIN + Biometrics enabled',
                                      'Naka-on ang PIN + Biometrics',
                                    )
                                  : t(
                                      'PIN lock enabled',
                                      'Naka-on ang PIN lock',
                                    ))
                            : t(
                                'Off · opens directly to dashboard',
                                'Naka-off · bukas agad',
                              ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        final navigator = Navigator.of(context);
                        final lockNow = await navigator.push<bool>(
                          MaterialPageRoute<bool>(
                            builder: (_) => OwnerLockSettingsPage(
                              widget.workspace,
                              biometric: widget.biometric,
                            ),
                          ),
                        );
                        if (!mounted) return;
                        await _load();
                        if (lockNow == true &&
                            _lockConfig.enabled &&
                            _lockConfig.hasPin &&
                            mounted) {
                          navigator.pop(true);
                          widget.onLockNow?.call();
                        }
                      },
                    ),
                    if (_lockConfig.enabled && widget.onLockNow != null) ...[
                      const Divider(height: 1),
                      ListTile(
                        key: const ValueKey('settings-lock-now'),
                        leading: Icon(Icons.phonelink_lock, color: c.danger),
                        title: Text(
                          t('Lock App Now', 'I-lock ang App Ngayon'),
                          style: TextStyle(
                            color: c.danger,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          widget.onLockNow?.call();
                        },
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),

                // Section 3: Preferences
                _SectionHeader(t('PREFERENCES', 'KAGUSTUHAN')),
                _SettingsCard(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('settings-language-toggle'),
                      secondary: Icon(Icons.translate, color: c.primary),
                      title: Text(
                        t('Filipino language', 'Wikang Filipino'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        t.filipino
                            ? 'Kasalukuyang wika: Filipino'
                            : 'Current language: English',
                      ),
                      value: t.filipino,
                      onChanged: (_) => t.toggle(),
                    ),
                    if (themeMode != null) ...[
                      const Divider(height: 1),
                      SwitchListTile(
                        key: const ValueKey('settings-dark-mode-toggle'),
                        secondary: Icon(
                          themeMode.darkMode
                              ? Icons.dark_mode_outlined
                              : Icons.light_mode_outlined,
                          color: c.primary,
                        ),
                        title: Text(
                          t('Dark mode', 'Dark mode'),
                          style: context.strongStyle.copyWith(fontSize: 16),
                        ),
                        subtitle: Text(
                          themeMode.darkMode
                              ? t(
                                  'Night shift theme active',
                                  'Naka-on ang tema sa gabi',
                                )
                              : t(
                                  'Daylight glare theme active',
                                  'Naka-on ang tema sa araw',
                                ),
                        ),
                        value: themeMode.darkMode,
                        onChanged: (_) => themeMode.toggle(),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),

                // Section 4: About
                _SectionHeader(t('ABOUT', 'TUNGKOL SA APP')),
                _SettingsCard(
                  children: [
                    ListTile(
                      leading: Icon(
                        Icons.storefront_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        'Sari POS',
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        t(
                          'Offline-first store POS · Local SQLite + Supabase Cloud Backup',
                          'Offline-first na POS · Lokal na SQLite + Supabase Cloud Backup',
                        ),
                      ),
                      trailing: Text(
                        kAppVersion,
                        style: TextStyle(
                          color: c.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('settings-privacy-policy'),
                      leading: Icon(
                        Icons.privacy_tip_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Privacy Policy', 'Privacy Policy'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        t(
                          'How Sari POS handles your store data (RA 10173)',
                          'Paano pinoprotektahan ang datos ng iyong tindahan',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showLegalDialog(
                        title: t('Privacy Policy', 'Privacy Policy'),
                        body: t(
                          'Sari POS stores daily sales, inventory, and utang records locally on your device. If you register an account, your email, store name, and encrypted-in-transit backups are stored privately in Supabase (ap-southeast-1) protected by Row-Level Security.\n\nCamera and photo library access are used on-device for barcode scanning and optional local product photos. Biometrics stay strictly on your device. We never sell your data or run ad trackers.\n\nYou can permanently delete your cloud account and backups anytime in Settings > User Profile > Delete Account.',
                          'Iniimbak ng Sari POS ang iyong mga benta, imbentaryo, at utang nang lokal sa iyong telepono. Kapag nagrehistro ka, ang iyong email, pangalan ng tindahan, at mga cloud backup ay nakatago nang pribado sa Supabase (ap-southeast-1).\n\nGinagamit lamang sa device ang camera at gallery para sa barcode scan at opsyonal na larawan ng paninda. Nananatili sa device ang biometrics. Maaari mong burahin nang permanente ang iyong account anumang oras sa Settings > Profile ng May-ari > Burahin ang Account.',
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      key: const ValueKey('settings-terms-of-service'),
                      leading: Icon(
                        Icons.description_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Terms of Service', 'Terms of Service'),
                        style: context.strongStyle.copyWith(fontSize: 16),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showLegalDialog(
                        title: t('Terms of Service', 'Terms of Service'),
                        body: t(
                          'You are responsible for the accuracy of your prices, stock counts, utang records, and verifying GCash/Maya transfers directly in your wallet app before confirming sales.\n\nNew registered stores receive a one-time 60-day trial upon completing setup, after which offline selling and latest manual cloud backup remain available on the Free Plan.',
                          'Ikaw ang may pananagutan sa katumpakan ng presyo, imbentaryo, tala ng utang, at pag-verify ng GCash/Maya transfers bago kumpirmahin ang benta.\n\nMay isang beses na 60-araw na trial ang bagong tindahan, at magpapatuloy ang offline selling at manual backup sa Free Plan pagkatapos.',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: fg),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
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

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: corners,
        side: BorderSide(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
