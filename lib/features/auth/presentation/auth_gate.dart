import 'package:flutter/material.dart';

import '../../../app/design.dart';
import '../../../l10n/language.dart';
import '../../catalog/application/barcode_scanner.dart';
import '../../catalog/application/store_workspace.dart';
import '../../checkout/application/checkout.dart';
import '../../cloud/application/cloud_gateway.dart';
import '../../cloud/domain/backup_and_account.dart';
import '../../dashboard/dashboard.dart';
import '../../security/domain/owner_lock.dart';
import '../domain/password_policy.dart';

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
      widget.cloudGateway ?? const UnavailableCloudGateway();
  StoreWorkspace? get _workspace => widget.checkout.store is StoreWorkspace
      ? widget.checkout.store as StoreWorkspace
      : null;

  bool _loading = true;
  bool _loadError = false;
  AccountBinding? _account;

  @override
  void initState() {
    super.initState();
    _loadAccount();
  }

  Future<void> _loadAccount() async {
    final ws = _workspace;
    if (!widget.requireAuth || ws == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = false;
        });
      }
      return;
    }
    try {
      final acct = await ws.getAccountBinding();
      if (!mounted) return;
      setState(() {
        _account = acct;
        _loading = false;
        _loadError = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = true;
      });
    }
  }

  void _retryLoad() {
    setState(() {
      _loading = true;
      _loadError = false;
    });
    _loadAccount();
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
    if (_loadError) {
      final t = Language.of(context);
      return Scaffold(
        body: SafeArea(
          child: SariEmptyState(
            icon: Icons.error_outline_rounded,
            title: t('Cannot open local store', 'Hindi mabuksan ang tindahan'),
            subtitle: t(
              'Check device storage and retry.',
              'Tingnan ang espasyo at subukang muli.',
            ),
            actionLabel: t('Retry', 'Subukang muli'),
            onAction: _retryLoad,
          ),
        ),
      );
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

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _isRegister = false;
  bool _busy = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(_onEmailFocusChange);
    _passwordFocus.addListener(_onPasswordFocusChange);
    _confirmFocus.addListener(_onConfirmFocusChange);
  }

  @override
  void dispose() {
    _emailFocus.removeListener(_onEmailFocusChange);
    _passwordFocus.removeListener(_onPasswordFocusChange);
    _confirmFocus.removeListener(_onConfirmFocusChange);
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  String? _validateEmail(Language t, String raw) {
    final email = raw.trim();
    if (!isValidEmail(email)) {
      return t('Please enter a valid email.', 'Maglagay ng tamang email.');
    }
    return null;
  }

  String? _validatePassword(Language t, String raw) {
    if (!_isRegister) return null;
    final eval = evaluatePassword(raw);
    if (eval.isTooLong) {
      return t(
        'Password must be at most $kMaxPasswordLength characters.',
        'Hanggang $kMaxPasswordLength letra lang ang password.',
      );
    }
    if (!eval.isAcceptableForRegistration) {
      return t(
        'Use at least 8 characters with a letter and a number.',
        'Gumamit ng 8+ letra na may titik at numero.',
      );
    }
    return null;
  }

  String? _validateConfirm(Language t, String confirm) {
    if (!_isRegister) return null;
    if (confirm.isEmpty || confirm != _password.text) {
      return t('Passwords do not match.', 'Hindi magkatugma ang password.');
    }
    return null;
  }

  void _onEmailFocusChange() {
    if (!_emailFocus.hasFocus && mounted) {
      final t = Language.of(context);
      setState(() => _emailError = _validateEmail(t, _email.text));
    }
  }

  void _onPasswordFocusChange() {
    if (!_passwordFocus.hasFocus && mounted && _isRegister) {
      final t = Language.of(context);
      setState(() {
        _passwordError = _validatePassword(t, _password.text);
        if (_confirmPassword.text.isNotEmpty) {
          _confirmError = _validateConfirm(t, _confirmPassword.text);
        }
      });
    }
  }

  void _onConfirmFocusChange() {
    if (!_confirmFocus.hasFocus && mounted && _isRegister) {
      final t = Language.of(context);
      setState(
        () => _confirmError = _validateConfirm(t, _confirmPassword.text),
      );
    }
  }

  Future<void> _submit() async {
    if (_busy) return;
    final t = Language.of(context);
    final email = _email.text.trim();
    final password = _password.text;
    final emailErr = _validateEmail(t, email);
    final passErr = _validatePassword(t, password);
    final confirmErr = _validateConfirm(t, _confirmPassword.text);
    if (emailErr != null || passErr != null || confirmErr != null) {
      setState(() {
        _emailError = emailErr;
        _passwordError = passErr;
        _confirmError = confirmErr;
        _error = null;
        _notice = null;
      });
      return;
    }

    setState(() {
      _busy = true;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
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
        final res = await widget.workspace.signInOnlineAccount(
          gateway: widget.gateway,
          email: email,
          password: password,
          autoRestoreLatest: true,
        );
        if (!mounted) return;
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
            _error = null;
            _passwordError = t(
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

  Future<void> _forgotPassword() async {
    if (_busy) return;
    final t = Language.of(context);
    var draftEmail = _email.text.trim();
    final submitted = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t('Reset Password', 'I-reset ang Password')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t(
                'Enter your registered email address to receive a password reset link.',
                'Ilagay ang nakarehistrong email para makatanggap ng password reset link.',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('forgot-password-email'),
              initialValue: draftEmail,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              onChanged: (v) => draftEmail = v,
              decoration: InputDecoration(
                labelText: t('Email address', 'Email'),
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
            key: const ValueKey('forgot-password-send'),
            style: dialogConfirmButtonStyle(context),
            onPressed: () => Navigator.pop(dialog, draftEmail.trim()),
            child: Text(t('Send Reset Link', 'Ipadala ang Link')),
          ),
        ],
      ),
    );
    if (submitted == null || !mounted) return;
    if (!isValidEmail(submitted)) {
      setState(() {
        _error = t('Enter a valid email address.', 'Maglagay ng tamang email.');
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
      await widget.gateway.requestPasswordReset(email: submitted);
      if (!mounted) return;
      setState(() {
        _notice = t(
          'Password reset link sent to $submitted. Check your inbox and spam folder.',
          'Naipadala na ang reset link sa $submitted. Tingnan ang iyong inbox.',
        );
      });
    } on BackupConflict catch (c) {
      if (!mounted) return;
      setState(() {
        _error = c == BackupConflict.offlineUnavailable
            ? t(
                'Internet connection is required to reset your password.',
                'Kailangan ng internet para i-reset ang password.',
              )
            : t(
                'Could not send reset email. Please try again.',
                'Hindi naipadala ang reset email. Subukang muli.',
              );
      });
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    key: const ValueKey('auth-hero-card'),
                    decoration: BoxDecoration(
                      color: context.colors.heroBg,
                      borderRadius: corners,
                      boxShadow: context.cardShadow,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            t(
                              'Welcome to SariPOS',
                              'Maligayang pagdating sa SariPOS',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: kFontHeading,
                              color: context.colors.onHero,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _isRegister
                                ? t(
                                    'Create your store account',
                                    'Gumawa ng account ng tindahan',
                                  )
                                : t(
                                    'Log in to your store',
                                    'Mag-log in sa iyong tindahan',
                                  ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.colors.onHero.withValues(
                                alpha: 0.9,
                              ),
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const SariStorefrontArtwork(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    Container(
                      key: const ValueKey('auth-error'),
                      padding: const EdgeInsets.all(12),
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
                    const SizedBox(height: 12),
                  ],
                  if (_notice != null) ...[
                    Container(
                      key: const ValueKey('auth-notice'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.colors.primarySoft,
                        borderRadius: corners,
                      ),
                      child: Text(
                        _notice!,
                        style: context.strongStyle.copyWith(fontSize: 15),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    key: const ValueKey('auth-email'),
                    controller: _email,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) {
                      if (_emailError != null) {
                        setState(() => _emailError = _validateEmail(t, v));
                      }
                    },
                    decoration: InputDecoration(
                      labelText: t('Email address', 'Email'),
                      errorText: _emailError,
                      filled: true,
                      fillColor: context.colors.surface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('auth-password'),
                    controller: _password,
                    focusNode: _passwordFocus,
                    obscureText: _obscurePassword,
                    textInputAction: _isRegister
                        ? TextInputAction.next
                        : TextInputAction.done,
                    onChanged: (v) {
                      setState(() {
                        if (v.isEmpty) _obscurePassword = true;
                        if (_passwordError != null) {
                          _passwordError = _isRegister
                              ? _validatePassword(t, v)
                              : null;
                        }
                        if (_isRegister &&
                            (_confirmError != null ||
                                _confirmPassword.text.isNotEmpty)) {
                          _confirmError = _validateConfirm(
                            t,
                            _confirmPassword.text,
                          );
                        }
                      });
                    },
                    onSubmitted: _isRegister ? null : (_) => _submit(),
                    decoration: InputDecoration(
                      labelText: t('Password', 'Password'),
                      errorText: _passwordError,
                      filled: true,
                      fillColor: context.colors.surface,
                      suffixIcon: _password.text.isEmpty
                          ? null
                          : IconButton(
                              key: const ValueKey(
                                'auth-toggle-password-visibility',
                              ),
                              tooltip: _obscurePassword
                                  ? t('Show password', 'Ipakita ang password')
                                  : t('Hide password', 'Itago ang password'),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                    ),
                  ),
                  if (_isRegister) ...[
                    const SizedBox(height: 8),
                    _PasswordStrengthIndicator(
                      key: const ValueKey('auth-password-strength'),
                      evaluation: evaluatePassword(_password.text),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('auth-confirm-password'),
                      controller: _confirmPassword,
                      focusNode: _confirmFocus,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      onChanged: (v) {
                        setState(() {
                          if (v.isEmpty) _obscureConfirm = true;
                          if (_confirmError != null) {
                            _confirmError = _validateConfirm(t, v);
                          }
                        });
                      },
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: t(
                          'Confirm password',
                          'Kumpirmahin ang password',
                        ),
                        errorText: _confirmError,
                        filled: true,
                        fillColor: context.colors.surface,
                        suffixIcon: _confirmPassword.text.isEmpty
                            ? null
                            : IconButton(
                                key: const ValueKey(
                                  'auth-toggle-confirm-visibility',
                                ),
                                tooltip: _obscureConfirm
                                    ? t('Show password', 'Ipakita ang password')
                                    : t('Hide password', 'Itago ang password'),
                                icon: Icon(
                                  _obscureConfirm
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t(
                        'By registering, you agree to the Sari POS Privacy Policy and Terms of Service.',
                        'Sa pagrehistro, sumasang-ayon ka sa Privacy Policy at Terms of Service ng Sari POS.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ] else ...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const ValueKey('auth-forgot-password'),
                        onPressed: _busy ? null : _forgotPassword,
                        child: Text(
                          t('Forgot password?', 'Nakalimutan ang password?'),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    key: ValueKey(
                      _isRegister
                          ? 'auth-register-button'
                          : 'auth-login-button',
                    ),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: context.colors.onPrimary,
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
                            _emailError = null;
                            _passwordError = null;
                            _confirmError = null;
                            _obscurePassword = true;
                            _obscureConfirm = true;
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
                  const SizedBox(height: 24),
                  Column(
                    key: const ValueKey('auth-footer'),
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Developed by JhenX with ',
                            style: TextStyle(
                              color: context.colors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Icon(
                            Icons.favorite,
                            size: 14,
                            color: context.colors.danger,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        kAppVersion,
                        style: TextStyle(
                          color: context.colors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthIndicator extends StatelessWidget {
  const _PasswordStrengthIndicator({super.key, required this.evaluation});

  final PasswordEvaluation evaluation;

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final c = context.colors;
    final empty = evaluation.isEmpty;
    final (String label, Color color) = switch (evaluation.strength) {
      PasswordStrength.weak => (t('Weak', 'Mahina'), c.danger),
      PasswordStrength.fair => (t('Fair', 'Katamtaman'), c.warning),
      PasswordStrength.good => (t('Good', 'Maganda'), c.info),
      PasswordStrength.strong => (t('Strong', 'Malakas'), c.success),
    };
    final filled = empty ? 0 : evaluation.filledSegments;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 5,
                  decoration: BoxDecoration(
                    color: i < filled ? color : c.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 8),
            Text(
              empty ? t('Password strength', 'Lakas ng password') : label,
              style: TextStyle(
                color: empty ? c.textSecondary : color,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _RuleCheck(
              met: evaluation.hasMinLength && !evaluation.isTooLong,
              label: t('8+ characters', '8+ na letra'),
            ),
            _RuleCheck(
              met: evaluation.hasLetter && evaluation.hasDigit,
              label: t('Letter & number', 'Titik at numero'),
            ),
          ],
        ),
      ],
    );
  }
}

class _RuleCheck extends StatelessWidget {
  const _RuleCheck({required this.met, required this.label});

  final bool met;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = met ? c.success : c.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle : Icons.radio_button_unchecked,
          size: 13,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t('Welcome to Sari POS!', 'Maligayang pagdating!'),
                    style: context.amountStyle,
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
                    decoration: BoxDecoration(
                      color: context.colors.primarySoft,
                      borderRadius: corners,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: context.colors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(
                              'You can change your name and store name anytime later in Settings.',
                              'Maaari mong palitan ang iyong pangalan at pangalan ng tindahan anumang oras sa Settings.',
                            ),
                            style: context.strongStyle.copyWith(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    key: const ValueKey('onboarding-owner-name'),
                    controller: _ownerName,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: t('Your Name', 'Iyong Pangalan'),
                      filled: true,
                      fillColor: context.colors.surface,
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
                      filled: true,
                      fillColor: context.colors.surface,
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('onboarding-done-button'),
                    onPressed: _busy ? null : _done,
                    child: _busy
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: context.colors.onPrimary,
                            ),
                          )
                        : Text(t('Done', 'Tapos')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
