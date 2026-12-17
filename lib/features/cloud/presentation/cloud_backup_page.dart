import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../application/cloud_gateway.dart';
import '../domain/backup_and_account.dart';
import '../domain/plan_entitlements.dart';

class CloudBackupPage extends StatefulWidget {
  const CloudBackupPage(this.workspace, {super.key, required this.gateway});

  final StoreWorkspace workspace;
  final CloudGateway gateway;

  @override
  State<CloudBackupPage> createState() => _CloudBackupPageState();
}

class _CloudBackupPageState extends State<CloudBackupPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _storeName = TextEditingController();

  AccountBinding? _account;
  RecoveryState _recovery = const RecoveryState();
  PlanEntitlement? _entitlement;
  List<CloudBackupMeta> _versions = const [];
  bool _loading = true;
  bool _busy = false;
  String? _statusMessage;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final account = await widget.workspace.getAccountBinding();
    final recovery = await widget.workspace.getRecoveryState();
    final entitlement = await widget.workspace.getPlanEntitlement();
    if (!mounted) return;
    setState(() {
      _account = account;
      _recovery = recovery;
      _entitlement = entitlement;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _storeName.dispose();
    super.dispose();
  }

  String _formatUtcMs(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(
      ms,
      isUtc: true,
    ).add(const Duration(hours: 8));
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    final h = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d $h:$min';
  }

  String _planLabel(
    PlanEntitlement ent,
    String Function(String, String) t,
  ) => switch (ent.status) {
    PlanStatus.setupIncomplete => t('Setup Incomplete', 'Hindi Pa Tapos'),
    PlanStatus.trialActive => t('60-Day Trial (Premium)', '60-Araw na Trial'),
    PlanStatus.trialGrace => t(
      'Trial Offline Grace (7d)',
      'Offline Grace (7 araw)',
    ),
    PlanStatus.paidActive => t('Premium Active', 'Aktibong Premium'),
    PlanStatus.paidGrace => t(
      'Premium Offline Grace (7d)',
      'Offline Grace (7 araw)',
    ),
    PlanStatus.trialExpired || PlanStatus.paidExpired => t('Free Plan', 'Free'),
  };

  Future<void> _register() async {
    if (_busy) return;
    final t = Language.of(context);
    if (!isValidEmail(_email.text) || _storeName.text.trim().isEmpty) {
      setState(() {
        _error = t(
          'Enter a valid email address and store name.',
          'Maglagay ng tamang email at pangalan ng tindahan.',
        );
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await widget.workspace.registerOnlineAccount(
        gateway: widget.gateway,
        email: _email.text,
        storeName: _storeName.text,
        password: _password.text.isEmpty ? null : _password.text,
      );
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Registered! Daily selling works offline without signing in again.',
            'Nakarehistro na! Gumagana ang benta kahit offline.',
          );
        });
      }
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _error = '${e.message}');
    } on BackupConflict catch (c) {
      if (!mounted) return;
      setState(() {
        _error = switch (c) {
          BackupConflict.offlineUnavailable => t(
            'Internet connection is needed once to register. Connect and retry.',
            'Kailangan ng internet sa unang pagrehistro. Subukang muli.',
          ),
          BackupConflict.emailConfirmationRequired => t(
            'Account created! Confirm the link sent to your email, then tap Register Online again.',
            'Nagawa na ang account! I-confirm ang link sa iyong email at i-tap muli ang Magrehistro Online.',
          ),
          _ => t('Registration failed. Please retry.', 'Hindi nakarehistro.'),
        };
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _completeSetup() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await widget.workspace.completeStoreSetup(gateway: widget.gateway);
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Store setup complete! 60-day trial started.',
            'Tapos na ang setup! Nagsimula na ang 60-araw na trial.',
          );
        });
      }
    } catch (_) {
      if (!mounted) return;
      await widget.workspace.completeStoreSetup();
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backupNow() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final meta = await widget.workspace.backupNow(widget.gateway);
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Backup saved through #${meta.throughSeq}.',
            'Na-backup hanggang #${meta.throughSeq}.',
          );
        });
      }
    } on BackupConflict {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Backup interrupted. Your previous successful backup is still safe. Tap Back Up Now to retry.',
          'Naputol ang backup. Ligtas pa rin ang dating backup. Subukang muli.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _autoSync() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final meta = await widget.workspace.autoSyncIfEligible(
        widget.gateway,
        recordDailyPoint: true,
      );
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = meta != null
              ? t(
                  'Auto-synced through #${meta.throughSeq}.',
                  'Na-auto-sync hanggang #${meta.throughSeq}.',
                )
              : t(
                  'No pending changes or automatic upload is unavailable on Free plan.',
                  'Walang nakabinbing pagbabago o hindi kasama sa Free plan.',
                );
        });
      }
    } on BackupConflict {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Upload interrupted. Pending changes will retry once online.',
          'Naputol ang upload. Susubukang muli kapag online.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refreshCloudVersions() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await widget.workspace.syncPlanWithCloud(widget.gateway);
      final list = await widget.workspace.listCloudBackups(widget.gateway);
      await _load();
      if (mounted) {
        setState(() {
          _versions = list;
          _statusMessage = t(
            'Plan synced. ${list.length} cloud backup version(s) available.',
            'Na-sync ang plan. ${list.length} backup ang handa.',
          );
        });
      }
    } on BackupConflict {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Could not reach cloud right now. Offline selling stays available.',
          'Hindi maabot ang cloud ngayon. Tuloy ang offline na benta.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreFromCloud({String? versionId}) async {
    if (_busy) return;
    final t = Language.of(context);
    final email = _account?.email ?? _email.text.trim();
    if (!isValidEmail(email)) {
      setState(() {
        _error = t(
          'Enter your registered email to restore.',
          'Ilagay ang nakarehistrong email para mag-restore.',
        );
      });
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Restore from cloud?', 'I-restore mula sa cloud?')),
        content: Text(
          t(
            'This replaces local store records with your verified cloud backup. Any unsaved local changes will be replaced.',
            'Papalitan nito ang lokal na tala ng napiling backup sa cloud.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-cloud-restore'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Restore Now', 'I-restore')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      await widget.workspace.restoreFromCloud(
        gateway: widget.gateway,
        email: email,
        password: _password.text.isEmpty ? null : _password.text,
        versionId: versionId,
      );
      await _load();
      if (mounted) {
        setState(() {
          _statusMessage = t(
            'Store restored from cloud backup.',
            'Naibalik ang datos mula sa cloud backup.',
          );
        });
      }
    } on BackupConflict catch (c) {
      if (!mounted) return;
      setState(() {
        _error = switch (c) {
          BackupConflict.emailConfirmationRequired => t(
            'Please confirm the link sent to your email first, then retry.',
            'I-confirm muna ang link sa iyong email at subukang muli.',
          ),
          BackupConflict.unauthorizedAccount => t(
            'This account does not have access to that store.',
            'Walang pahintulot ang account na ito.',
          ),
          BackupConflict.noBackupFound => t(
            'No cloud backup found for this account yet.',
            'Wala pang backup ang account na ito.',
          ),
          BackupConflict.offlineUnavailable => t(
            'Internet connection is required to restore from cloud.',
            'Kailangan ng internet para mag-restore.',
          ),
          _ => t(
            'Backup file could not be verified. Local records were kept safe.',
            'Hindi ma-verify ang backup. Ligtas ang lokal na tala.',
          ),
        };
      });
    } on ArgumentError {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Enter your password (at least 6 characters) to restore.',
          'Ilagay ang iyong password (6+ letra) para mag-restore.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final ent = _entitlement;
    return DemoPage(
      title: t('Account & Cloud Backup', 'Account at Backup'),
      activeTab: AppTab.settings,
      showBottomNav: false,
      back: _busy ? null : () => Navigator.maybePop(context),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: context.colors.dangerSoft,
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: context.colors.danger,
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
                      color: context.colors.primarySoft,
                      borderRadius: corners,
                    ),
                    child: Text(_statusMessage!, style: context.strongStyle),
                  ),
                  gap,
                ],
                if (_account == null) ...[
                  Container(
                    key: const ValueKey('first-use-connectivity-notice'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.infoSoft,
                      borderRadius: corners,
                    ),
                    child: Text(
                      t(
                        'An internet connection is needed once to register your store and enable cloud backup. Routine daily selling works offline.',
                        'Kailangan ng internet nang isang beses para magrehistro at makapag-backup. Gumagana ang araw-araw na benta kahit offline.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('reg-email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Owner email', 'Email ng may-ari'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  gap,
                  TextField(
                    key: const ValueKey('reg-password'),
                    controller: _password,
                    obscureText: true,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t(
                        'Password (6+ chars for Supabase)',
                        'Password (6+ letra para sa Supabase)',
                      ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  gap,
                  TextField(
                    key: const ValueKey('reg-store-name'),
                    controller: _storeName,
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: t('Store name', 'Pangalan ng tindahan'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  gap,
                  FilledButton(
                    key: const ValueKey('register-online-button'),
                    onPressed: _busy ? null : _register,
                    child: Text(t('Register Online', 'Magrehistro Online')),
                  ),
                  gap,
                  OutlinedButton(
                    key: const ValueKey('restore-existing-button'),
                    onPressed: _busy ? null : () => _restoreFromCloud(),
                    child: Text(
                      t(
                        'Restore Existing Store',
                        'I-restore ang Dating Tindahan',
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    key: const ValueKey('plan-status-card'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: corners,
                      border: Border.all(color: context.colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_account!.storeName, style: context.strongStyle),
                        Text(
                          _account!.email,
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        if (ent != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${t('Plan', 'Plano')}: ${_planLabel(ent, t.call)}',
                            style: context.strongStyle,
                          ),
                          if (ent.activeExpiresAt != null)
                            Text(
                              '${t('Valid until', 'Hanggang')}: ${_formatUtcMs(ent.activeExpiresAt!)}',
                              style: TextStyle(
                                color: context.colors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          _recovery.hasBackup
                              ? '${t('Last backup', 'Huling backup')}: ${_formatUtcMs(_recovery.lastSuccessAt!)}'
                              : t(
                                  'Last backup: None yet',
                                  'Huling backup: Wala pa',
                                ),
                          style: context.strongStyle,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _recovery.hasPendingChanges
                              ? t(
                                  '${_recovery.pendingCount} pending change(s) not yet backed up',
                                  '${_recovery.pendingCount} pagbabago ang hindi pa naka-backup',
                                )
                              : t(
                                  'All changes backed up',
                                  'Lahat ng pagbabago ay naka-backup',
                                ),
                          style: TextStyle(
                            color: context.colors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (ent != null && ent.status == PlanStatus.setupIncomplete)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FilledButton(
                        key: const ValueKey('complete-setup-button'),
                        onPressed: _busy ? null : _completeSetup,
                        child: Text(
                          t(
                            'Complete Setup & Start 60-Day Trial',
                            'Tapusin ang Setup (60-Araw Trial)',
                          ),
                        ),
                      ),
                    ),
                  FilledButton(
                    key: const ValueKey('backup-now-button'),
                    onPressed: _busy ? null : _backupNow,
                    child: Text(t('Back Up Now', 'Mag-backup Ngayon')),
                  ),
                  if (ent != null && ent.canAutoBackup) ...[
                    gap,
                    OutlinedButton(
                      key: const ValueKey('auto-sync-button'),
                      onPressed: _busy ? null : _autoSync,
                      child: Text(
                        t('Auto-Sync Pending Now', 'Auto-Sync Ngayon'),
                      ),
                    ),
                  ],
                  gap,
                  OutlinedButton(
                    key: const ValueKey('sync-plan-button'),
                    onPressed: _busy ? null : _refreshCloudVersions,
                    child: Text(
                      t(
                        'Sync Plan & Check Cloud Versions',
                        'I-sync ang Plan at Mga Backup',
                      ),
                    ),
                  ),
                  gap,
                  OutlinedButton(
                    key: const ValueKey('restore-cloud-button'),
                    onPressed: _busy ? null : () => _restoreFromCloud(),
                    child: Text(
                      t('Restore Latest from Cloud', 'I-restore ang Huli'),
                    ),
                  ),
                  if (_versions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      t('Cloud Recovery Points', 'Mga Backup sa Cloud'),
                      style: strong,
                    ),
                    const SizedBox(height: 6),
                    for (final v in _versions)
                      Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          dense: true,
                          title: Text(
                            v.backupKind == BackupKind.dailyPoint
                                ? '${t('Daily point', 'Arawang backup')} ${v.dayKey ?? ''}'
                                : t('Latest backup', 'Pinakabagong backup'),
                            style: context.strongStyle,
                          ),
                          subtitle: Text(
                            '#${v.throughSeq} · ${_formatUtcMs(v.publishedAt)}',
                            style: TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          trailing: TextButton(
                            onPressed: _busy
                                ? null
                                : () =>
                                      _restoreFromCloud(versionId: v.versionId),
                            child: Text(t('Restore', 'I-restore')),
                          ),
                        ),
                      ),
                  ],
                ],
              ],
            ),
    );
  }
}
