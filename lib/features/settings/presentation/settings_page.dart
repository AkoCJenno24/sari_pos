import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../cloud/domain/plan_entitlements.dart';
import '../../cloud/presentation/cloud_backup_page.dart';
import '../../security/domain/owner_lock.dart';
import '../../security/presentation/owner_lock_page.dart';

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
  OwnerLockConfig _lockConfig = const OwnerLockConfig(enabled: false);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final account = await widget.workspace.getAccountBinding();
    final entitlement = await widget.workspace.getPlanEntitlement();
    final lockConfig = await widget.workspace.getOwnerLockConfig();
    if (!mounted) return;
    setState(() {
      _account = account;
      _entitlement = entitlement;
      _lockConfig = lockConfig;
      _loading = false;
    });
  }

  String _planSummary(PlanEntitlement? ent, String Function(String, String) t) {
    if (ent == null) return t('Not registered', 'Hindi pa nakarehistro');
    return switch (ent.status) {
      PlanStatus.setupIncomplete => t('Setup incomplete', 'Hindi pa tapos'),
      PlanStatus.trialActive => t(
        '60-day trial active',
        'Aktibong 60-araw trial',
      ),
      PlanStatus.trialGrace || PlanStatus.paidGrace => t(
        'Offline grace active',
        'Aktibong offline grace',
      ),
      PlanStatus.paidActive => t('Premium active', 'Aktibong Premium'),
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
    var draftOwner = _account!.ownerName;
    var draftName = _account!.storeName;
    final saved = await showDialog<({String owner, String store})>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Store Profile', 'Profile ng Tindahan')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const ValueKey('settings-owner-name-input'),
              initialValue: draftOwner,
              onChanged: (v) => draftOwner = v,
              decoration: InputDecoration(
                labelText: t('Your Name', 'Iyong Pangalan'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('settings-store-name-input'),
              initialValue: draftName,
              autofocus: true,
              onChanged: (v) => draftName = v,
              decoration: InputDecoration(
                labelText: t('Store Name', 'Pangalan ng Tindahan'),
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('settings-store-name-save'),
            onPressed: () => Navigator.pop(dialog, (
              owner: draftOwner.trim(),
              store: draftName.trim(),
            )),
            child: Text(t('Save', 'I-save')),
          ),
        ],
      ),
    );
    if (saved == null || saved.store.isEmpty || !mounted) return;
    try {
      await widget.workspace.updateStoreProfile(
        storeName: saved.store,
        ownerName: saved.owner,
        gateway: widget.gateway,
      );
    } catch (_) {
      // Offline fallback: update local store profile without blocking.
      await widget.workspace.updateStoreProfile(
        storeName: saved.store,
        ownerName: saved.owner,
      );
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

  Future<void> _signOut() async {
    final t = Language.of(context);
    final navigator = Navigator.of(context);
    final recovery = await widget.workspace.getRecoveryState();
    if (!mounted) return;
    final warning = recovery.hasPendingChanges
        ? t(
            'You have ${recovery.pendingCount} change(s) not yet backed up to the cloud. Are you sure you want to log out?',
            'May ${recovery.pendingCount} pagbabago na hindi pa naka-backup. Sigurado ka bang mag-log out?',
          )
        : t(
            'Log out of this store account? You can log back in anytime.',
            'Mag-log out sa account na ito? Maaari kang mag-log in muli anumang oras.',
          );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Log Out?', 'Mag-log Out?')),
        content: Text(warning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-logout-button'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Log Out', 'Mag-log Out')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await widget.workspace.signOutAccount(gateway: widget.gateway);
    if (!mounted) return;
    navigator.pop();
    widget.onSignedOut?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      back: () => Navigator.maybePop(context),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              children: [
                Text(t('Settings', 'Mga Setting'), style: amount),
                const SizedBox(height: 12),

                // Section 1: Store Settings
                _SectionHeader(t('STORE SETTINGS', 'MGA SETTING NG TINDAHAN')),
                _SettingsCard(
                  children: [
                    ListTile(
                      key: const ValueKey('settings-store-profile'),
                      leading: const Icon(
                        Icons.storefront_outlined,
                        color: teal,
                      ),
                      title: Text(
                        t('Store Profile', 'Profile ng Tindahan'),
                        style: strong.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _account != null
                            ? [
                                if (_account!.ownerName.isNotEmpty)
                                  _account!.ownerName,
                                _account!.storeName,
                              ].join(' · ')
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
                      key: const ValueKey('shortcut-backup'),
                      leading: const Icon(
                        Icons.cloud_done_outlined,
                        color: teal,
                      ),
                      title: Text(
                        t(
                          'Account, Plan & Cloud Backup',
                          'Account at Cloud Backup',
                        ),
                        style: strong.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        _account != null
                            ? _planSummary(_entitlement, t.call)
                            : t(
                                'Register once online to enable backup & restore',
                                'Magrehistro online para sa backup at restore',
                              ),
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
                      leading: const Icon(Icons.lock_outline, color: teal),
                      title: Text(
                        t(
                          'Owner Lock (PIN & Biometrics)',
                          'Owner Lock (PIN at Biometrics)',
                        ),
                        style: strong.copyWith(fontSize: 16),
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
                        leading: const Icon(Icons.phonelink_lock, color: error),
                        title: Text(
                          t('Lock App Now', 'I-lock ang App Ngayon'),
                          style: const TextStyle(
                            color: error,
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
                      secondary: const Icon(Icons.translate, color: teal),
                      title: Text(
                        t('Filipino language', 'Wikang Filipino'),
                        style: strong.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        t.filipino
                            ? 'Kasakuluyang wika: Filipino'
                            : 'Current language: English',
                      ),
                      value: t.filipino,
                      onChanged: (_) => t.toggle(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Section 4: About
                _SectionHeader(t('ABOUT', 'TUNGKOL SA APP')),
                _SettingsCard(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.storefront_outlined,
                        color: teal,
                      ),
                      title: Text(
                        'Sari POS',
                        style: strong.copyWith(fontSize: 16),
                      ),
                      subtitle: Text(
                        t(
                          'Offline-first store POS · Local SQLite + Supabase Cloud Backup',
                          'Offline-first na POS · Lokal na SQLite + Supabase Cloud Backup',
                        ),
                      ),
                      trailing: const Text(
                        'v1.0.0',
                        style: TextStyle(
                          color: Color(0xff526b65),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_account != null && widget.onSignedOut != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const ValueKey('settings-logout-button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: error,
                      minimumSize: const Size(48, 50),
                    ),
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout),
                    label: Text(t('Log Out', 'Mag-log Out')),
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
      style: const TextStyle(
        color: Color(0xff526b65),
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
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: corners,
      side: const BorderSide(color: Color(0xffc6ddd5)),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}
