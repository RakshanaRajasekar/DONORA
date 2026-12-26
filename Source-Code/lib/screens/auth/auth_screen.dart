import 'package:material_ui/material_ui.dart';

import '../../state/auth_store.dart';
import '../../widgets/donara_logo.dart';

class AuthScreen extends StatefulWidget {
  final AuthStore authStore;
  const AuthScreen({super.key, required this.authStore});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

enum _AuthMode { signIn, register }

enum _LoginMethod { password, phoneOtp }

class _AuthScreenState extends State<AuthScreen> {
  _AuthMode _mode = _AuthMode.signIn;
  _LoginMethod _loginMethod = _LoginMethod.password;

  final _signInFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  // Sign-in controllers
  final _identifierCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  final _otpPhoneCtrl = TextEditingController();
  final _otpCodeCtrl = TextEditingController();

  // Registration controllers
  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPhoneCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();

  bool _hideLoginPassword = true;
  bool _hideRegPassword = true;
  bool _hideRegConfirm = true;
  bool _otpSent = false;
  bool _busy = false;
  String? _errorText;
  String? _demoOtpHint;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _otpPhoneCtrl.dispose();
    _otpCodeCtrl.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPhoneCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmCtrl.dispose();
    super.dispose();
  }

  void _clearMessages() {
    setState(() {
      _errorText = null;
      _demoOtpHint = null;
    });
  }

  Future<void> _handlePasswordLogin() async {
    if (!_signInFormKey.currentState!.validate()) return;
    _clearMessages();
    setState(() => _busy = true);
    final res = await widget.authStore.loginWithPassword(
      identifier: _identifierCtrl.text,
      password: _loginPasswordCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!res.success) _errorText = res.error;
    });
  }

  Future<void> _handleRequestOtp() async {
    _clearMessages();
    setState(() => _busy = true);
    final res = await widget.authStore.requestOtp(_otpPhoneCtrl.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (res.success) {
        _otpSent = true;
        _demoOtpHint = res.debugOtp;
      } else {
        _errorText = res.error;
      }
    });
  }

  Future<void> _handleVerifyOtp() async {
    if (_otpCodeCtrl.text.trim().length != 6) {
      setState(() => _errorText = 'Enter the 6-digit OTP code.');
      return;
    }
    _clearMessages();
    setState(() => _busy = true);
    final res = await widget.authStore.verifyOtpAndLogin(
      phone: _otpPhoneCtrl.text,
      otp: _otpCodeCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!res.success) _errorText = res.error;
    });
  }

  Future<void> _handleRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;
    _clearMessages();
    setState(() => _busy = true);
    final res = await widget.authStore.register(
      fullName: _regNameCtrl.text,
      email: _regEmailCtrl.text,
      phone: _regPhoneCtrl.text,
      password: _regPasswordCtrl.text,
      confirmPassword: _regConfirmCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!res.success) _errorText = res.error;
    });
  }

  void _openForgotPassword() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ForgotPasswordSheet(authStore: widget.authStore),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Top gradient header backdrop
          Container(
            height: 260,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF042F2E),
                  Color(0xFF0F766E),
                  Color(0xFF115E59),
                ],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                children: [
                  // Brand header
                  const DonaraLogo(size: 78),
                  const SizedBox(height: 12),
                  const Text(
                    'Donara',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _mode == _AuthMode.signIn
                        ? 'Secure sign in to manage donations'
                        : 'Create your secure Donara account',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Main auth card
                  Card(
                    elevation: isDark ? 0 : 4,
                    shadowColor: Colors.black.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Mode Switcher
                          SegmentedButton<_AuthMode>(
                            segments: const [
                              ButtonSegment(
                                value: _AuthMode.signIn,
                                label: Text('Sign In'),
                                icon: Icon(Icons.login_rounded, size: 18),
                              ),
                              ButtonSegment(
                                value: _AuthMode.register,
                                label: Text('Register'),
                                icon: Icon(
                                  Icons.person_add_alt_1_rounded,
                                  size: 18,
                                ),
                              ),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (s) {
                              _clearMessages();
                              setState(() {
                                _mode = s.first;
                                _otpSent = false;
                              });
                            },
                          ),
                          const SizedBox(height: 18),

                          if (_errorText != null) ...[
                            _BannerMessage(
                              text: _errorText!,
                              color: cs.error,
                              icon: Icons.error_outline_rounded,
                            ),
                            const SizedBox(height: 12),
                          ],

                          if (_demoOtpHint != null) ...[
                            _BannerMessage(
                              text:
                                  'Demo verification OTP: $_demoOtpHint (valid 2 min)',
                              color: const Color(0xFF0F766E),
                              icon: Icons.verified_user_outlined,
                            ),
                            const SizedBox(height: 12),
                          ],

                          if (_mode == _AuthMode.signIn)
                            _buildSignInContent(context)
                          else
                            _buildRegisterContent(context),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lock_outline_rounded,
                        size: 15,
                        color: cs.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Protected with salted SHA-256 hashing & lockout guard',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignInContent(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Login method chips
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Email / Password')),
                selected: _loginMethod == _LoginMethod.password,
                onSelected: (_) {
                  _clearMessages();
                  setState(() => _loginMethod = _LoginMethod.password);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('Phone + OTP')),
                selected: _loginMethod == _LoginMethod.phoneOtp,
                onSelected: (_) {
                  _clearMessages();
                  setState(() => _loginMethod = _LoginMethod.phoneOtp);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (_loginMethod == _LoginMethod.password)
          Form(
            key: _signInFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _identifierCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email or Phone Number',
                    prefixIcon: Icon(Icons.alternate_email_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter your email or phone'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _loginPasswordCtrl,
                  obscureText: _hideLoginPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () => setState(
                        () => _hideLoginPassword = !_hideLoginPassword,
                      ),
                      icon: Icon(
                        _hideLoginPassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your password' : null,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _openForgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 4),
                FilledButton(
                  onPressed: _busy ? null : _handlePasswordLogin,
                  child: _busy
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Sign In'),
                ),
              ],
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _otpPhoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Registered Phone Number',
                  hintText: '+91 98400 12345',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              if (_otpSent) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _otpCodeCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                    labelText: '6-Digit Verification Code',
                    prefixIcon: Icon(Icons.pin_outlined),
                    counterText: '',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (!_otpSent)
                FilledButton.icon(
                  onPressed: _busy ? null : _handleRequestOtp,
                  icon: const Icon(Icons.sms_outlined, size: 18),
                  label: const Text('Send OTP'),
                )
              else ...[
                FilledButton.icon(
                  onPressed: _busy ? null : _handleVerifyOtp,
                  icon: const Icon(Icons.verified_rounded, size: 18),
                  label: const Text('Verify & Sign In'),
                ),
                TextButton(
                  onPressed: _busy ? null : _handleRequestOtp,
                  child: Text(
                    'Resend OTP',
                    style: TextStyle(color: cs.primary),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildRegisterContent(BuildContext context) {
    final strength = AuthStore.evaluatePassword(_regPasswordCtrl.text);

    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _regNameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
            validator: (v) => (v == null || v.trim().length < 2)
                ? 'Enter your full name'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regEmailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: (v) => AuthStore.isValidEmail(v ?? '')
                ? null
                : 'Enter a valid email address',
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPhoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+91 98400 12345',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: (v) => AuthStore.isValidPhone(v ?? '')
                ? null
                : 'Enter a valid phone (10–15 digits)',
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _regPasswordCtrl,
            obscureText: _hideRegPassword,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _hideRegPassword = !_hideRegPassword),
                icon: Icon(
                  _hideRegPassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (v) => AuthStore.evaluatePassword(v ?? '').isStrongEnough
                ? null
                : 'Use 8+ chars with upper, lower, digit & symbol',
          ),
          if (_regPasswordCtrl.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            _PasswordStrengthBar(strength: strength),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: _regConfirmCtrl,
            obscureText: _hideRegConfirm,
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              prefixIcon: const Icon(Icons.lock_reset_rounded),
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _hideRegConfirm = !_hideRegConfirm),
                icon: Icon(
                  _hideRegConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (v) =>
                v == _regPasswordCtrl.text ? null : 'Passwords do not match',
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _busy ? null : _handleRegister,
            child: _busy
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Create Secure Account'),
          ),
        ],
      ),
    );
  }
}

class _BannerMessage extends StatelessWidget {
  final String text;
  final Color color;
  final IconData icon;

  const _BannerMessage({
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  final PasswordStrength strength;
  const _PasswordStrengthBar({required this.strength});

  @override
  Widget build(BuildContext context) {
    final color = switch (strength.score) {
      <= 0.4 => const Color(0xFFDC2626),
      <= 0.6 => const Color(0xFFD97706),
      <= 0.8 => const Color(0xFF0369A1),
      _ => const Color(0xFF15803D),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: strength.score,
            minHeight: 6,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Strength: ${strength.label}',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _ForgotPasswordSheet extends StatefulWidget {
  final AuthStore authStore;
  const _ForgotPasswordSheet({required this.authStore});

  @override
  State<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<_ForgotPasswordSheet> {
  final _identifierCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _codeSent = false;
  String? _error;
  String? _demoOtp;

  @override
  void dispose() {
    _identifierCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() {
      _error = null;
      _demoOtp = null;
    });
    final res = await widget.authStore.requestOtp(_identifierCtrl.text);
    if (!mounted) return;
    setState(() {
      if (res.success) {
        _codeSent = true;
        _demoOtp = res.debugOtp;
      } else {
        _error = res.error;
      }
    });
  }

  Future<void> _reset() async {
    setState(() => _error = null);
    final res = await widget.authStore.resetPasswordWithOtp(
      identifier: _identifierCtrl.text,
      otp: _otpCtrl.text,
      newPassword: _newPassCtrl.text,
      confirmPassword: _confirmCtrl.text,
    );
    if (!mounted) return;
    if (res.success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.info ?? 'Password updated.')),
      );
    } else {
      setState(() => _error = res.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Reset Password',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your registered email or phone number to receive a 6-digit verification code.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            if (_error != null) ...[
              _BannerMessage(
                text: _error!,
                color: Theme.of(context).colorScheme.error,
                icon: Icons.error_outline_rounded,
              ),
              const SizedBox(height: 10),
            ],
            if (_demoOtp != null) ...[
              _BannerMessage(
                text: 'Demo reset OTP: $_demoOtp',
                color: const Color(0xFF0F766E),
                icon: Icons.verified_user_outlined,
              ),
              const SizedBox(height: 10),
            ],
            TextField(
              controller: _identifierCtrl,
              decoration: const InputDecoration(
                labelText: 'Email or Phone Number',
                prefixIcon: Icon(Icons.alternate_email_rounded),
              ),
            ),
            if (_codeSent) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: const InputDecoration(
                  labelText: '6-Digit Reset Code',
                  counterText: '',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _newPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Strong Password',
                  prefixIcon: Icon(Icons.lock_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm New Password',
                  prefixIcon: Icon(Icons.lock_reset_rounded),
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _codeSent ? _reset : _sendCode,
              child: Text(_codeSent ? 'Update Password' : 'Send Reset Code'),
            ),
          ],
        ),
      ),
    );
  }
}
