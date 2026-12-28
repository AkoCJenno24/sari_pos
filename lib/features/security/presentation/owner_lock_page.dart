import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/store_workspace.dart';
import '../domain/owner_lock.dart';

class OwnerLockOverlay extends StatefulWidget {
  const OwnerLockOverlay({
    super.key,
    required this.config,
    required this.biometric,
    required this.onUnlocked,
  });

  final OwnerLockConfig config;
  final BiometricAuthenticator biometric;
  final VoidCallback onUnlocked;

  @override
  State<OwnerLockOverlay> createState() => _OwnerLockOverlayState();
}

class _OwnerLockOverlayState extends State<OwnerLockOverlay> {
  final _pin = TextEditingController();
  String? _error;
  bool _biometricAvailable = false;
  bool _busy = false;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    if (!widget.config.biometricEnabled) return;
    try {
      final available = await widget.biometric.isAvailable();
      if (mounted) setState(() => _biometricAvailable = available);
    } catch (_) {
      if (mounted) setState(() => _biometricAvailable = false);
    }
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _tryPin() {
    final t = Language.of(context);
    final now = DateTime.now();
    if (_lockoutUntil != null && now.isBefore(_lockoutUntil!)) {
      final remaining = _lockoutUntil!.difference(now).inSeconds + 1;
      setState(() {
        _error = t(
          'Too many attempts. Try again in ${remaining}s.',
          'Masyadong maraming mali. Subukan ulit sa loob ng ${remaining}s.',
        );
      });
      return;
    }
    if (widget.config.checkPin(_pin.text)) {
      _failedAttempts = 0;
      _lockoutUntil = null;
      widget.onUnlocked();
    } else {
      _failedAttempts++;
      if (_failedAttempts >= kMaxPinAttemptsBeforeLockout) {
        _lockoutUntil = now.add(kPinLockoutDuration);
        _failedAttempts = 0;
        setState(() {
          _error = t(
            'Too many attempts. Try again in ${kPinLockoutDuration.inSeconds}s.',
            'Masyadong maraming mali. Subukan ulit sa loob ng ${kPinLockoutDuration.inSeconds}s.',
          );
        });
      } else {
        final left = kMaxPinAttemptsBeforeLockout - _failedAttempts;
        setState(() {
          _error = t(
            'Incorrect PIN. Records stay hidden. ($left ${left == 1 ? 'attempt' : 'attempts'} left)',
            'Maling PIN. Nakatago pa rin ang mga tala. ($left pagsubok na lang)',
          );
        });
      }
    }
  }

  Future<void> _tryBiometric() async {
    if (_busy) return;
    final t = Language.of(context);
    setState(() => _busy = true);
    try {
      final ok = await widget.biometric.authenticate(
        t('Unlock Sari POS', 'Buksan ang Sari POS'),
      );
      if (!mounted) return;
      if (ok) {
        _failedAttempts = 0;
        _lockoutUntil = null;
        widget.onUnlocked();
      } else {
        setState(() {
          _error = t(
            'Biometric check did not succeed. Use your PIN.',
            'Hindi nagtagumpay ang biometric. Gamitin ang PIN.',
          );
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Biometric check did not succeed. Use your PIN.',
          'Hindi nagtagumpay ang biometric. Gamitin ang PIN.',
        );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return PopScope(
      canPop: false,
      child: DemoPage(
        showBottomNav: false,
        child: Center(
          child: ListView(
            shrinkWrap: true,
            children: [
              Icon(Icons.lock_outline, size: 56, color: context.colors.primary),
              gap,
              Text(
                t('App Locked', 'Naka-lock ang app'),
                style: context.amountStyle,
                textAlign: TextAlign.center,
              ),
              gap,
              Text(
                t(
                  'Enter your owner PIN to view store records.',
                  'Ilagay ang iyong PIN para makita ang mga tala.',
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('unlock-pin-field'),
                controller: _pin,
                obscureText: true,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _tryPin(),
                decoration: InputDecoration(
                  labelText: t('Owner PIN', 'Owner PIN'),
                ),
              ),
              if (_error != null) ...[
                gap,
                Text(
                  _error!,
                  key: const ValueKey('unlock-pin-error'),
                  style: TextStyle(
                    color: context.colors.danger,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              gap,
              FilledButton(
                key: const ValueKey('unlock-pin-button'),
                onPressed: _tryPin,
                child: Text(t('Unlock', 'Buksan')),
              ),
              if (_biometricAvailable) ...[
                gap,
                OutlinedButton.icon(
                  key: const ValueKey('unlock-biometric-button'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  onPressed: _tryBiometric,
                  icon: const Icon(Icons.fingerprint),
                  label: Text(
                    t('Unlock with Biometrics', 'Buksan gamit ang Biometrics'),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                t(
                  'Works offline. Store details stay hidden until unlocked.',
                  'Gumagana kahit offline. Nakatago ang detalye ng tindahan hanggang mabuksan.',
                ),
                key: const ValueKey('unlock-offline-note'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.colors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OwnerLockSettingsPage extends StatefulWidget {
  const OwnerLockSettingsPage(
    this.workspace, {
    super.key,
    required this.biometric,
  });

  final StoreWorkspace workspace;
  final BiometricAuthenticator biometric;

  @override
  State<OwnerLockSettingsPage> createState() => _OwnerLockSettingsPageState();
}

class _OwnerLockSettingsPageState extends State<OwnerLockSettingsPage> {
  final _pin = TextEditingController();
  OwnerLockConfig _config = const OwnerLockConfig(enabled: false);
  bool _loading = true;
  bool _saving = false;
  bool _biometricSupported = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final cfg = await widget.workspace.getOwnerLockConfig();
      bool bio = false;
      try {
        bio = await widget.biometric.isAvailable();
      } catch (_) {
        bio = false;
      }
      if (!mounted) return;
      setState(() {
        _config = cfg;
        _biometricSupported = bio;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = Language.of(context)(
          'Could not load app lock settings.',
          'Hindi mabasa ang settings ng app lock.',
        );
      });
    }
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<bool> _verifyCurrentPinIfEnabled() async {
    if (!_config.enabled || !_config.hasPin) return true;
    final t = Language.of(context);
    var enteredPin = '';
    String? dialogErr;
    final verified = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            t('Verify Current PIN', 'Kumpirmahin ang Kasalukuyang PIN'),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('verify-current-pin-field'),
                  autofocus: true,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  onChanged: (v) {
                    enteredPin = v;
                    if (dialogErr != null) {
                      setDialogState(() => dialogErr = null);
                    }
                  },
                  onSubmitted: (_) {
                    if (_config.checkPin(enteredPin)) {
                      Navigator.pop(ctx, true);
                    } else {
                      setDialogState(() {
                        dialogErr = t('Incorrect PIN.', 'Maling PIN.');
                      });
                    }
                  },
                  decoration: InputDecoration(
                    labelText: t('Current PIN', 'Kasalukuyang PIN'),
                    errorText: dialogErr,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t('Cancel', 'Kanselahin')),
            ),
            FilledButton(
              key: const ValueKey('confirm-current-pin-button'),
              style: dialogConfirmButtonStyle(ctx),
              onPressed: () {
                if (_config.checkPin(enteredPin)) {
                  Navigator.pop(ctx, true);
                } else {
                  setDialogState(() {
                    dialogErr = t('Incorrect PIN.', 'Maling PIN.');
                  });
                }
              },
              child: Text(t('Confirm', 'Kumpirmahin')),
            ),
          ],
        ),
      ),
    );
    return verified == true;
  }

  Future<void> _enableWithPin() async {
    if (_saving) return;
    final t = Language.of(context);
    if (!isValidPinFormat(_pin.text)) {
      setState(() {
        _error = t(
          'Enter a 4 to 6 digit numeric PIN.',
          'Maglagay ng 4 hanggang 6 na numerong PIN.',
        );
      });
      return;
    }
    if (!await _verifyCurrentPinIfEnabled()) return;
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      final salt = const Uuid().v4();
      final next = OwnerLockConfig(
        enabled: true,
        biometricEnabled: _config.biometricEnabled,
        pinSalt: salt,
        pinHash: hashPin(_pin.text, salt),
      );
      await widget.workspace.saveOwnerLockConfig(next);
      _pin.clear();
      if (!mounted) return;
      setState(() {
        _config = next;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = t(
          'Could not save PIN. Try again.',
          'Hindi nai-save ang PIN. Subukan ulit.',
        );
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _disableLock() async {
    if (_saving) return;
    if (!await _verifyCurrentPinIfEnabled()) return;
    if (!mounted) return;
    setState(() => _saving = true);
    try {
      final next = OwnerLockConfig(
        enabled: false,
        biometricEnabled: false,
        pinSalt: _config.pinSalt,
        pinHash: _config.pinHash,
      );
      await widget.workspace.saveOwnerLockConfig(next);
      if (!mounted) return;
      setState(() {
        _config = next;
        _error = null;
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final next = OwnerLockConfig(
        enabled: _config.enabled,
        biometricEnabled: value,
        pinSalt: _config.pinSalt,
        pinHash: _config.pinHash,
      );
      await widget.workspace.saveOwnerLockConfig(next);
      if (!mounted) return;
      setState(() => _config = next);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
      title: t('Owner App Lock', 'Lock ng May-ari'),
      activeTab: AppTab.settings,
      showBottomNav: false,
      back: () => Navigator.pop(context, false),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                Text(
                  t(
                    'Protect store records on this phone offline. No employee accounts required.',
                    'Protektahan ang mga tala kahit offline. Walang kailangang employee account.',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    borderRadius: corners,
                    border: Border.all(color: context.colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _config.enabled
                                  ? t('App lock is ON', 'Naka-ON ang app lock')
                                  : t(
                                      'App lock is OFF',
                                      'Naka-OFF ang app lock',
                                    ),
                              style: context.strongStyle,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _config.enabled
                                  ? context.colors.primarySoft
                                  : context.colors.elevatedSurface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _config.enabled ? 'ON' : 'OFF',
                              style: TextStyle(
                                color: _config.enabled
                                    ? context.colors.primaryStrong
                                    : context.colors.textSecondary,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        t(
                          'Locks when the app is closed and reopened, or when you tap Lock App Now.',
                          'Magla-lock kapag isinara at binuksan muli ang app, o kapag pinindot ang Lock App Now.',
                        ),
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      gap,
                      TextField(
                        key: const ValueKey('setup-pin-field'),
                        controller: _pin,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: t('4–6 digit PIN', '4–6 na numerong PIN'),
                        ),
                      ),
                      if (_error != null) ...[
                        gap,
                        Text(
                          _error!,
                          style: TextStyle(
                            color: context.colors.danger,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                      gap,
                      FilledButton(
                        key: const ValueKey('enable-lock-button'),
                        onPressed: _saving ? null : _enableWithPin,
                        child: Text(
                          _config.enabled
                              ? t('Update PIN', 'Palitan ang PIN')
                              : t('Enable App Lock', 'I-on ang App Lock'),
                        ),
                      ),
                      if (_config.enabled) ...[
                        if (_biometricSupported)
                          SwitchListTile(
                            key: const ValueKey('biometric-switch'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              t(
                                'Allow biometric unlock',
                                'Payagan ang biometric unlock',
                              ),
                            ),
                            value: _config.biometricEnabled,
                            onChanged: _saving ? null : _toggleBiometric,
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              t(
                                'Biometrics not available on this device — PIN unlock works offline.',
                                'Walang biometrics sa device na ito — gumagana ang PIN kahit offline.',
                              ),
                              style: TextStyle(
                                color: context.colors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        gap,
                        OutlinedButton.icon(
                          key: const ValueKey('lock-now-button'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: _saving
                              ? null
                              : () => Navigator.pop(context, true),
                          icon: const Icon(Icons.lock_outline),
                          label: Text(t('Lock App Now', 'I-lock Ngayon')),
                        ),
                        TextButton(
                          key: const ValueKey('disable-lock-button'),
                          onPressed: _saving ? null : _disableLock,
                          child: Text(
                            t('Disable App Lock', 'I-off ang App Lock'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
