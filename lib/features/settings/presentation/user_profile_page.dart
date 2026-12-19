import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../cloud/presentation/cloud_backup_page.dart';

/// Dedicated owner profile & account lifecycle screen separated from Store
/// Profile: displays personal identity, editable owner name, email, linked
/// store, password reset, log out, and permanent account deletion.
class UserProfilePage extends StatefulWidget {
  const UserProfilePage(
    this.workspace, {
    super.key,
    required this.gateway,
    this.onSignedOut,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final VoidCallback? onSignedOut;

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  AccountBinding? _account;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final account = await widget.workspace.getAccountBinding();
    if (!mounted) return;
    setState(() {
      _account = account;
      _loading = false;
    });
  }

  String _initials(AccountBinding account) {
    final source = account.ownerName.trim().isNotEmpty
        ? account.ownerName.trim()
        : account.email.trim();
    if (source.isEmpty) return 'U';
    final parts = source
        .split(RegExp(r'[\s@._-]+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first[0].toUpperCase();
  }

  String _formatDate(int utcMs) {
    if (utcMs <= 0) return '—';
    final dt = DateTime.fromMillisecondsSinceEpoch(
      utcMs,
      isUtc: true,
    ).add(const Duration(hours: 8));
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _editName() async {
    final account = _account;
    if (account == null || _busy) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var draftName = account.ownerName;
    final saved = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Edit Your Name', 'I-edit ang Iyong Pangalan')),
        content: TextFormField(
          key: const ValueKey('user-profile-name-input'),
          initialValue: draftName,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (v) => draftName = v,
          decoration: InputDecoration(
            labelText: t('Your Name', 'Iyong Pangalan'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('user-profile-name-save'),
            onPressed: () => Navigator.pop(dialog, draftName.trim()),
            child: Text(t('Save', 'I-save')),
          ),
        ],
      ),
    );
    if (saved == null || !mounted) return;
    if (saved.isEmpty) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t('Please enter your name.', 'Maglagay ng iyong pangalan.'),
          ),
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      try {
        await widget.workspace.updateUserProfile(
          ownerName: saved,
          gateway: widget.gateway,
        );
      } catch (_) {
        // Offline fallback: save locally without blocking.
        await widget.workspace.updateUserProfile(ownerName: saved);
      }
      if (!mounted) return;
      await _load();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              t('User profile updated.', 'Na-update ang iyong profile.'),
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final account = _account;
    if (account == null || _busy) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Reset Password?', 'I-reset ang Password?')),
        content: Text(
          t(
            'Send a password reset link to ${account.email}?',
            'Magpadala ng password reset link sa ${account.email}?',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(t('Cancel', 'Kanselahin')),
          ),
          FilledButton(
            key: const ValueKey('confirm-reset-password-button'),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(t('Send Reset Link', 'Ipadala ang Link')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.gateway.requestPasswordReset(email: account.email);
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              t(
                'Password reset link sent to ${account.email}. Check your inbox.',
                'Naipadala na ang reset link sa ${account.email}. Tingnan ang inbox.',
              ),
            ),
          ),
        );
    } on BackupConflict catch (c) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            c == BackupConflict.offlineUnavailable
                ? t(
                    'Internet connection is required to reset your password.',
                    'Kailangan ng internet para i-reset ang password.',
                  )
                : t(
                    'Could not send reset email right now. Please try again.',
                    'Hindi naipadala ang reset email ngayon. Subukang muli.',
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    if (_busy) return;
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
            'Log out of this account? You can log back in anytime.',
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
    setState(() => _busy = true);
    try {
      await widget.workspace.signOutAccount(gateway: widget.gateway);
      if (!mounted) return;
      navigator.popUntil((route) => route.isFirst);
      widget.onSignedOut?.call();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    if (_busy) return;
    final t = Language.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    var typed = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (dialog, setDialogState) => AlertDialog(
          title: Text(t('Delete Account Permanently?', 'Burahin ang Account?')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t(
                    'This permanently deletes your Sari POS cloud account and all cloud backups. This cannot be undone. Type DELETE to confirm.',
                    'Permanenteng buburahin nito ang iyong cloud account at lahat ng cloud backup. Hindi na ito maibabalik. I-type ang DELETE para kumpirmahin.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('delete-account-confirm-input'),
                  autofocus: true,
                  onChanged: (v) => setDialogState(() => typed = v.trim()),
                  decoration: const InputDecoration(hintText: 'DELETE'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-delete-account-button'),
              style: dialogConfirmButtonStyle(dialog).copyWith(
                backgroundColor: WidgetStatePropertyAll(context.colors.danger),
                foregroundColor: WidgetStatePropertyAll(
                  Theme.of(dialog).brightness == Brightness.dark
                      ? const Color(0xFF450A0A)
                      : Colors.white,
                ),
              ),
              onPressed: typed.toUpperCase() == 'DELETE'
                  ? () => Navigator.pop(dialog, true)
                  : null,
              child: Text(t('Delete Account', 'Burahin')),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.workspace.deleteAccount(gateway: widget.gateway);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            t(
              'Account and cloud backups permanently deleted.',
              'Permanenteng nabura ang account at mga cloud backup.',
            ),
          ),
        ),
      );
      navigator.popUntil((route) => route.isFirst);
      widget.onSignedOut?.call();
    } on BackupConflict catch (c) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            c == BackupConflict.offlineUnavailable
                ? t(
                    'Internet connection is required to delete your cloud account.',
                    'Kailangan ng internet para burahin ang cloud account.',
                  )
                : t(
                    'Could not delete account right now. Please log in again and retry.',
                    'Hindi mabura ang account ngayon. Mag-log in muli at subukan.',
                  ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final account = _account;
    return DemoPage(
      title: t('User Profile', 'Profile ng May-ari'),
      activeTab: AppTab.settings,
      showBottomNav: false,
      back: _busy ? null : () => Navigator.maybePop(context),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : account == null
          ? ListView(
              padding: const EdgeInsets.only(top: 12),
              children: [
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
                        t('No signed-in account yet', 'Wala pang naka-sign in'),
                        style: context.strongStyle.copyWith(fontSize: 17),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        t(
                          'Register or sign in once online to save your owner profile and enable cloud backup.',
                          'Magrehistro o mag-sign in online nang isang beses para mai-save ang iyong profile at cloud backup.',
                        ),
                        style: TextStyle(color: c.textSecondary),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        key: const ValueKey('user-profile-open-register'),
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
                          t('Register or Sign In', 'Magrehistro o Mag-sign In'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.only(top: 8, bottom: 48),
              children: [
                // Identity Header Card
                Container(
                  key: const ValueKey('user-profile-header'),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: corners,
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: c.primarySoft,
                        child: Text(
                          _initials(account),
                          style: TextStyle(
                            color: c.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              account.ownerName.isNotEmpty
                                  ? account.ownerName
                                  : t('Store Owner', 'May-ari ng Tindahan'),
                              style: context.strongStyle.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              account.email,
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${t('Member since', 'Miyembro mula')} ${_formatDate(account.registeredAt)}',
                              style: TextStyle(
                                color: c.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Personal Details
                _ProfileSectionHeader(
                  t('PERSONAL DETAILS', 'PERSONAL NA IMPORMASYON'),
                ),
                _ProfileCard(
                  children: [
                    ListTile(
                      key: const ValueKey('user-profile-edit-name'),
                      leading: Icon(Icons.badge_outlined, color: c.primary),
                      title: Text(
                        t('Your Name', 'Iyong Pangalan'),
                        style: context.strongStyle.copyWith(fontSize: 15),
                      ),
                      subtitle: Text(
                        account.ownerName.isNotEmpty
                            ? account.ownerName
                            : t('Tap to add your name', 'I-tap para maglagay'),
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: _busy ? null : _editName,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.email_outlined, color: c.primary),
                      title: Text(
                        t('Email Address', 'Email'),
                        style: context.strongStyle.copyWith(fontSize: 15),
                      ),
                      subtitle: Text(account.email),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.storefront_outlined,
                        color: c.primary,
                      ),
                      title: Text(
                        t('Linked Store', 'Nakakonektang Tindahan'),
                        style: context.strongStyle.copyWith(fontSize: 15),
                      ),
                      subtitle: Text(account.storeName),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Account Security & Lifecycle
                _ProfileSectionHeader(
                  t('ACCOUNT & SECURITY', 'ACCOUNT AT SEGURIDAD'),
                ),
                _ProfileCard(
                  children: [
                    ListTile(
                      key: const ValueKey('user-profile-reset-password'),
                      leading: Icon(Icons.key_outlined, color: c.primary),
                      title: Text(
                        t('Reset Password', 'I-reset ang Password'),
                        style: context.strongStyle.copyWith(fontSize: 15),
                      ),
                      subtitle: Text(
                        t(
                          'Send a password reset link to your email',
                          'Magpadala ng reset link sa iyong email',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _busy ? null : _sendPasswordReset,
                    ),
                  ],
                ),
                if (widget.onSignedOut != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    key: const ValueKey('user-profile-logout-button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.danger,
                      side: BorderSide(color: c.border),
                      minimumSize: const Size(48, 50),
                    ),
                    onPressed: _busy ? null : _signOut,
                    icon: const Icon(Icons.logout),
                    label: Text(t('Log Out', 'Mag-log Out')),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    key: const ValueKey('user-profile-delete-account-button'),
                    style: TextButton.styleFrom(
                      foregroundColor: c.danger,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: _busy ? null : _deleteAccount,
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(t('Delete Account', 'Burahin ang Account')),
                  ),
                ],
              ],
            ),
    );
  }
}

class _ProfileSectionHeader extends StatelessWidget {
  const _ProfileSectionHeader(this.label);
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.children});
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
