import 'package:flutter/material.dart';

import 'main.dart';
import 'signup_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_scope.dart';
import 'widgets/ambient_background.dart';
import 'widgets/brand_mark.dart';
import 'widgets/gradient_button.dart';
import 'widgets/theme_toggle.dart';

/// Demo sign-in details.
///
/// The prototype has no backend, so credentials are never stored or checked:
/// any valid-looking email plus a password of six or more characters opens the
/// dashboard. These values simply prefill the form for convenience.
const String kDemoEmail = 'alex@university.edu';
const String kDemoPassword = '123123';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _isLoading = false);
    _openDashboard();
  }

  Future<void> _googleLogin() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);
    _openDashboard();
  }

  void _openDashboard({bool guest = false}) {
    final controller = ThemeScope.of(context);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => IndexDashboardScreen(
          isDarkMode: controller.isDark,
          onToggleTheme: controller.toggle,
          isGuest: guest,
        ),
      ),
    );
  }

  /// Prefills the demo credentials so reviewers never have to guess them.
  void _useDemoAccount() {
    // Reset first: FormState.reset() restores the fields' original (empty)
    // values and would wipe anything written to the controllers afterwards.
    _formKey.currentState?.reset();
    setState(() {
      _emailController.text = kDemoEmail;
      _passwordController.text = kDemoPassword;
    });
  }

  void _openSignup() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController =
        TextEditingController(text: _emailController.text.trim());
    final resetFormKey = GlobalKey<FormState>();
    var isResetLoading = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              icon: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.brandColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_reset_rounded,
                  color: context.brandColor,
                  size: 24,
                ),
              ),
              title: const Text('Reset your password'),
              content: Form(
                key: resetFormKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enter your university email and we will send you a secure reset link.',
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: context.mutedText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: resetEmailController,
                      enabled: !isResetLoading,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        hintText: 'you@university.edu',
                        prefixIcon:
                            Icon(Icons.alternate_email_rounded, size: 20),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Please enter your email';
                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isResetLoading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: isResetLoading
                      ? null
                      : () async {
                          if (!(resetFormKey.currentState?.validate() ??
                              false)) {
                            return;
                          }
                          setDialogState(() => isResetLoading = true);
                          await Future.delayed(
                            const Duration(milliseconds: 900),
                          );
                          if (!dialogContext.mounted) return;
                          final email = resetEmailController.text.trim();
                          Navigator.pop(dialogContext);
                          _showMessage('Reset link sent to $email');
                        },
                  child: isResetLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Send link'),
                ),
              ],
            );
          },
        );
      },
    );

    resetEmailController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 920;
              final horizontal = constraints.maxWidth < 420 ? 16.0 : 32.0;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.symmetric(
                  horizontal: horizontal,
                  vertical: AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.huge,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: isWide
                          ? IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    flex: 11,
                                    child: _BrandPanel(
                                      onExplore: () =>
                                          _openDashboard(guest: true),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xxl),
                                  Expanded(
                                    flex: 9,
                                    child: _AuthCard(
                                      formKey: _formKey,
                                      emailController: _emailController,
                                      passwordController: _passwordController,
                                      emailFocus: _emailFocus,
                                      passwordFocus: _passwordFocus,
                                      obscurePassword: _obscurePassword,
                                      isLoading: _isLoading,
                                      rememberMe: _rememberMe,
                                      onToggleObscure: () => setState(
                                        () => _obscurePassword =
                                            !_obscurePassword,
                                      ),
                                      onToggleRemember: (value) =>
                                          setState(() => _rememberMe = value),
                                      onLogin: _login,
                                      onGoogleLogin: _googleLogin,
                                      onForgotPassword:
                                          _showForgotPasswordDialog,
                                      onSignup: _openSignup,
                                      onUseDemo: _useDemoAccount,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _AuthCard(
                                  formKey: _formKey,
                                  emailController: _emailController,
                                  passwordController: _passwordController,
                                  emailFocus: _emailFocus,
                                  passwordFocus: _passwordFocus,
                                  obscurePassword: _obscurePassword,
                                  isLoading: _isLoading,
                                  rememberMe: _rememberMe,
                                  onToggleObscure: () => setState(
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                  onToggleRemember: (value) =>
                                      setState(() => _rememberMe = value),
                                  onLogin: _login,
                                  onGoogleLogin: _googleLogin,
                                  onForgotPassword: _showForgotPasswordDialog,
                                  onSignup: _openSignup,
                                  onUseDemo: _useDemoAccount,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl + 4),
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.35),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -80,
            child: _Orb(size: 240, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Positioned(
            left: -60,
            bottom: -90,
            child: _Orb(size: 220, color: Colors.white.withValues(alpha: 0.05)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Icon(
                      Icons.hub_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Connect.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              const Text(
                'Study better,\ntogether.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  height: 1.08,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.6,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Find the study circle that fits your course, keep the conversation '
                'in one place and walk into every exam prepared.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.76),
                  fontSize: 14.5,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _FeatureRow(
                icon: Icons.search_rounded,
                text: 'Browse study groups by department and subject',
              ),
              const SizedBox(height: 12),
              const _FeatureRow(
                icon: Icons.forum_rounded,
                text: 'Chat, share notes and see who is online',
              ),
              const SizedBox(height: 12),
              const _FeatureRow(
                icon: Icons.insights_rounded,
                text: 'Track members, open seats and activity at a glance',
              ),
              const SizedBox(height: AppSpacing.xxl),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: Row(
                  children: [
                    const _MiniAvatar(initials: 'SK'),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '"Found my HCI group in minutes and we aced the finals."',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sara Khan · Software Engineering',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.62),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: onExplore,
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Colors.white,
                ),
                label: const Text(
                  'Browse groups without signing in',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.obscurePassword,
    required this.isLoading,
    required this.rememberMe,
    required this.onToggleObscure,
    required this.onToggleRemember,
    required this.onLogin,
    required this.onGoogleLogin,
    required this.onForgotPassword,
    required this.onSignup,
    required this.onUseDemo,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final bool obscurePassword;
  final bool isLoading;
  final bool rememberMe;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool> onToggleRemember;
  final VoidCallback onLogin;
  final VoidCallback onGoogleLogin;
  final VoidCallback onForgotPassword;
  final VoidCallback onSignup;
  final VoidCallback onUseDemo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl + 2),
      decoration: BoxDecoration(
        color:
            context.cardColor.withValues(alpha: context.isDark ? 0.92 : 0.95),
        borderRadius: AppRadii.sheet,
        border: Border.all(color: context.borderColor),
        boxShadow: AppShadows.soft(context),
      ),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                BrandMark(size: 46),
                Spacer(),
                ThemeToggle(),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Welcome back',
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 6),
            Text(
              'Sign in to pick up where your study group left off.',
              style: TextStyle(fontSize: 13.5, color: context.mutedText),
            ),
            const SizedBox(height: AppSpacing.xl),
            TextFormField(
              controller: emailController,
              focusNode: emailFocus,
              enabled: !isLoading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              style: const TextStyle(fontSize: 14),
              decoration: const InputDecoration(
                labelText: 'University email',
                hintText: 'you@university.edu',
                prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
              ),
              onFieldSubmitted: (_) => passwordFocus.requestFocus(),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Please enter your email';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: passwordController,
              focusNode: passwordFocus,
              enabled: !isLoading,
              obscureText: obscurePassword,
              keyboardType: TextInputType.visiblePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                suffixIcon: IconButton(
                  tooltip: obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: onToggleObscure,
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ),
              onFieldSubmitted: (_) => onLogin(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                if (value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: rememberMe,
                    onChanged: isLoading
                        ? null
                        : (value) => onToggleRemember(value ?? false),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                    side: BorderSide(color: context.strongBorderColor),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Remember me',
                  style: TextStyle(fontSize: 12.5, color: context.mutedText),
                ),
                const Spacer(),
                TextButton(
                  onPressed: onForgotPassword,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            GradientButton(
              label: 'Sign in',
              icon: Icons.arrow_forward_rounded,
              isLoading: isLoading,
              onPressed: isLoading ? null : onLogin,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: Divider(color: context.borderColor)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'OR CONTINUE WITH',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w600,
                      color: context.mutedText,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: context.borderColor)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: isLoading ? null : onGoogleLogin,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.subtleFill,
                      shape: BoxShape.circle,
                      border: Border.all(color: context.borderColor),
                    ),
                    child: const Text(
                      'G',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF4285F4),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Continue with Google'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _DemoCredentialsNote(onUseDemo: onUseDemo),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'New to Connect?',
                  style: TextStyle(fontSize: 13, color: context.mutedText),
                ),
                TextButton(
                  onPressed: onSignup,
                  child: const Text('Create an account'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Spells out the demo sign-in details and offers a one-tap fill.
class _DemoCredentialsNote extends StatelessWidget {
  const _DemoCredentialsNote({required this.onUseDemo});

  final VoidCallback onUseDemo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: context.brandColor.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: context.brandColor.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: context.brandColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Demo account: $kDemoEmail · password $kDemoPassword',
              style: TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: context.mutedText,
              ),
            ),
          ),
          TextButton(
            onPressed: onUseDemo,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(0, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Use it', style: TextStyle(fontSize: 11.5)),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.82),
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  const _MiniAvatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}
