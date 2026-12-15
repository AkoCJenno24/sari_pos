import 'package:material_ui/material_ui.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/barcode_scanner.dart';
import '../../catalog/application/store_workspace.dart';
import '../../checkout/application/checkout.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../dashboard/dashboard.dart';
import '../../security/domain/owner_lock.dart';

/// Root authentication & onboarding gate:
/// - Logged in & setup complete -> Dashboard directly (works offline)
/// - Logged in & setup unfinished -> New User Onboarding
/// - Not logged in -> Login / Register screen
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.checkout,
    required this.scanner,
    required this.biometric,
    this.cloudGateway,
    this.requireAuth = true,
  });

  final Checkout checkout;
  final BarcodeScanner scanner;
  final BiometricAuthenticator biometric;
  final CloudGateway? cloudGateway;
  final bool requireAuth;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final CloudGateway _gateway =
      widget.cloudGateway ?? SimulatedCloudGateway();
  StoreWorkspace? get _workspace => widget.checkout.store is StoreWorkspace
      ? widget.checkout.store as StoreWorkspace
      : null;

  bool _loading = true;
  AccountBinding? _account;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    final ws = _workspace;
    if (!widget.requireAuth || ws == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final acct = await ws.getAccountBinding();
    if (!mounted) return;
    setState(() {
      _account = acct;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ws = _workspace;
    if (!widget.requireAuth || ws == null) {
      return Dashboard(
        widget.checkout,
        scanner: widget.scanner,
        biometric: widget.biometric,
        cloudGateway: _gateway,
      );
    }
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final account = _account;
    if (account == null) {
      return LoginPage(
        workspace: ws,
        gateway: _gateway,
        onAuthenticated: (binding) => setState(() => _account = binding),
      );
    }
    if (!account.isSetupComplete) {
      return OnboardingPage(
        workspace: ws,
        gateway: _gateway,
        account: account,
        onCompleted: (updated) => setState(() => _account = updated),
      );
    }
    return Dashboard(
      widget.checkout,
      scanner: widget.scanner,
      biometric: widget.biometric,
      cloudGateway: _gateway,
      onSignedOut: () => setState(() => _account = null),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.workspace,
    required this.gateway,
    required this.onAuthenticated,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final ValueChanged<AccountBinding> onAuthenticated;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _isRegister = false;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    final t = Language.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    if (!isValidEmail(email)) {
      setState(() {
        _error = t('Enter a valid email address.', 'Maglagay ng tamang email.');
        _notice = null;
      });
      return;
    }
    if (password.length < 6) {
      setState(() {
        _error = t(
          'Password must be at least 6 characters.',
          'Ang password ay dapat hindi bababa sa 6 na letra.',
        );
        _notice = null;
      });
      return;
    }
    if (_isRegister && password != _confirmPassword.text) {
      setState(() {
        _error = t('Passwords do not match.', 'Hindi magkatugma ang password.');
        _notice = null;
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });

    try {
      if (_isRegister) {
        final binding = await widget.workspace.registerOnlineAccount(
          gateway: widget.gateway,
          email: email,
          storeName: '',
          password: password,
          completeSetup: false,
          rejectExisting: true,
        );
        if (!mounted) return;
        widget.onAuthenticated(binding);
      } else {
        final messenger = ScaffoldMessenger.of(context);
        final res = await widget.workspace.signInOnlineAccount(
          gateway: widget.gateway,
          email: email,
          password: password,
          autoRestoreLatest: true,
        );
        if (!mounted) return;
        if (res.restoredBackup) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                t(
                  'Welcome back! Latest cloud backup restored.',
                  'Maligayang pagbabalik! Naibalik ang huling cloud backup.',
                ),
              ),
            ),
          );
        }
        widget.onAuthenticated(res.binding);
      }
    } on BackupConflict catch (c) {
      if (!mounted) return;
      setState(() {
        switch (c) {
          case BackupConflict.emailAlreadyRegistered:
            _error = t(
              'This email is already registered. Please log in instead.',
              'Nakarehistro na ang email na ito. Mag-log in na lang.',
            );
          case BackupConflict.emailConfirmationRequired:
            _notice = t(
              'Account created! Confirm the link sent to your email, then log in to finish setup.',
              'Nagawa na ang account! I-confirm ang link sa iyong email, pagkatapos ay mag-log in.',
            );
            _isRegister = false;
          case BackupConflict.offlineUnavailable:
            _error = t(
              'Internet connection is required to sign in or register. Daily selling works offline afterward.',
              'Kailangan ng internet para mag-log in o magrehistro. Offline na ang benta pagkatapos.',
            );
          case BackupConflict.unauthorizedAccount:
            _error = t(
              'Invalid email or password. Please try again.',
              'Maling email o password. Subukang muli.',
            );
          default:
            _error = t(
              'Could not complete request. Please try again.',
              'Hindi nakumpleto. Subukang muli.',
            );
        }
      });
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _error = '${e.message}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(20),
              shrinkWrap: true,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: teal,
                    borderRadius: corners,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: const BoxDecoration(
                          color: gold,
                          borderRadius: corners,
                        ),
                        child: const Icon(
                          Icons.storefront,
                          color: ink,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Sari POS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isRegister
                            ? t(
                                'Create your store account',
                                'Gumawa ng account ng tindahan',
                              )
                            : t(
                                'Log in to your store',
                                'Mag-log in sa iyong tindahan',
                              ),
                        style: const TextStyle(color: mint, fontSize: 15),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Container(
                    key: const ValueKey('auth-error'),
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xffffede7),
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_notice != null) ...[
                  Container(
                    key: const ValueKey('auth-notice'),
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: mint,
                      borderRadius: corners,
                    ),
                    child: Text(_notice!, style: strong.copyWith(fontSize: 15)),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  key: const ValueKey('auth-email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t('Email address', 'Email'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('auth-password'),
                  controller: _password,
                  obscureText: true,
                  textInputAction: _isRegister
                      ? TextInputAction.next
                      : TextInputAction.done,
                  onSubmitted: _isRegister ? null : (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: t('Password', 'Password'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('auth-confirm-password'),
                    controller: _confirmPassword,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: t(
                        'Confirm password',
                        'Kumpirmahin ang password',
                      ),
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: ValueKey(
                    _isRegister ? 'auth-register-button' : 'auth-login-button',
                  ),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isRegister
                              ? t('Register', 'Magrehistro')
                              : t('Log In', 'Mag-log In'),
                        ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  key: const ValueKey('auth-toggle-mode'),
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _isRegister = !_isRegister;
                          _error = null;
                          _notice = null;
                        }),
                  child: Text(
                    _isRegister
                        ? t(
                            'Already have an account? Log in.',
                            'May account ka na? Mag-log in.',
                          )
                        : t(
                            "Don't have an account? Register here.",
                            'Wala pang account? Magrehistro dito.',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.workspace,
    required this.gateway,
    required this.account,
    required this.onCompleted,
  });

  final StoreWorkspace workspace;
  final CloudGateway gateway;
  final AccountBinding account;
  final ValueChanged<AccountBinding> onCompleted;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final _ownerName = TextEditingController(text: widget.account.ownerName);
  late final _storeName = TextEditingController(
    text: widget.account.storeName == 'My Store'
        ? ''
        : widget.account.storeName,
  );
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _ownerName.dispose();
    _storeName.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    if (_busy) return;
    final t = Language.of(context);
    final owner = _ownerName.text.trim();
    final store = _storeName.text.trim();
    if (owner.isEmpty || store.isEmpty) {
      setState(() {
        _error = t(
          'Please enter both your name and your store name.',
          'Ilagay ang iyong pangalan at pangalan ng tindahan.',
        );
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      try {
        await widget.workspace.completeStoreSetup(
          gateway: widget.gateway,
          ownerName: owner,
          storeName: store,
        );
      } catch (_) {
        // Offline fallback: finish local setup so owner can start selling.
        await widget.workspace.completeStoreSetup(
          ownerName: owner,
          storeName: store,
        );
      }
      final updated = await widget.workspace.getAccountBinding();
      if (!mounted || updated == null) return;
      widget.onCompleted(updated);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: ListView(
              padding: const EdgeInsets.all(20),
              shrinkWrap: true,
              children: [
                Text(
                  t('Welcome to Sari POS!', 'Maligayang pagdating!'),
                  style: amount,
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    'Tell us a little about you and your store to get started.',
                    'Ilagay ang iyong pangalan at pangalan ng tindahan para makapagsimula.',
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  key: const ValueKey('onboarding-settings-notice'),
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: mint,
                    borderRadius: corners,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, color: teal),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t(
                            'You can change your name and store name anytime later in Settings.',
                            'Maaari mong palitan ang iyong pangalan at pangalan ng tindahan anumang oras sa Settings.',
                          ),
                          style: strong.copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xffffede7),
                      borderRadius: corners,
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  key: const ValueKey('onboarding-owner-name'),
                  controller: _ownerName,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: t('Your Name', 'Iyong Pangalan'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('onboarding-store-name'),
                  controller: _storeName,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _done(),
                  decoration: InputDecoration(
                    labelText: t('Store Name', 'Pangalan ng Tindahan'),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  key: const ValueKey('onboarding-done-button'),
                  onPressed: _busy ? null : _done,
                  child: _busy
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(t('Done', 'Tapos')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
