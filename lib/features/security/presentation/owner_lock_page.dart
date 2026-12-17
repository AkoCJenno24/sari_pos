import 'package:material_ui/material_ui.dart';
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

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    if (!widget.config.biometricEnabled) return;
    final available = await widget.biometric.isAvailable();
    if (mounted) setState(() => _biometricAvailable = available);
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _tryPin() {
    final t = Language.of(context);
    if (widget.config.checkPin(_pin.text)) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = t(
          'Incorrect PIN. Records stay hidden.',
          'Maling PIN. Nakatago pa rin ang mga tala.',
        );
      });
    }
  }

  Future<void> _tryBiometric() async {
    final t = Language.of(context);
    final ok = await widget.biometric.authenticate(
      t('Unlock Sari POS', 'Buksan ang Sari POS'),
    );
    if (!mounted) return;
    if (ok) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = t(
          'Biometric check did not succeed. Use your PIN.',
          'Hindi nagtagumpay ang biometric. Gamitin ang PIN.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return DemoPage(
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
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _tryPin(),
              decoration: InputDecoration(
                labelText: t('Owner PIN', 'Owner PIN'),
                border: const OutlineInputBorder(),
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
          ],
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
  bool _biometricSupported = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cfg = await widget.workspace.getOwnerLockConfig();
    final bio = await widget.biometric.isAvailable();
    if (!mounted) return;
    setState(() {
      _config = cfg;
      _biometricSupported = bio;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _enableWithPin() async {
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
  }

  Future<void> _disableLock() async {
    final next = OwnerLockConfig(
      enabled: false,
      biometricEnabled: false,
      pinSalt: _config.pinSalt,
      pinHash: _config.pinHash,
    );
    await widget.workspace.saveOwnerLockConfig(next);
    if (!mounted) return;
    setState(() => _config = next);
  }

  Future<void> _toggleBiometric(bool value) async {
    final next = OwnerLockConfig(
      enabled: _config.enabled,
      biometricEnabled: value,
      pinSalt: _config.pinSalt,
      pinHash: _config.pinHash,
    );
    await widget.workspace.saveOwnerLockConfig(next);
    if (!mounted) return;
    setState(() => _config = next);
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
                      Text(
                        _config.enabled
                            ? t('App lock is ON', 'Naka-ON ang app lock')
                            : t('App lock is OFF', 'Naka-OFF ang app lock'),
                        style: context.strongStyle,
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
                          border: const OutlineInputBorder(),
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
                        onPressed: _enableWithPin,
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
                            onChanged: _toggleBiometric,
                          ),
                        gap,
                        OutlinedButton.icon(
                          key: const ValueKey('lock-now-button'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => Navigator.pop(context, true),
                          icon: const Icon(Icons.lock_outline),
                          label: Text(t('Lock App Now', 'I-lock Ngayon')),
                        ),
                        TextButton(
                          key: const ValueKey('disable-lock-button'),
                          onPressed: _disableLock,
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
