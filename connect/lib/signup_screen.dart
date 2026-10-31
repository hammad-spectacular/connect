import 'package:flutter/material.dart';

import 'main.dart';
import 'theme/app_theme.dart';
import 'theme/theme_scope.dart';
import 'widgets/ambient_background.dart';
import 'widgets/brand_mark.dart';
import 'widgets/gradient_button.dart';
import 'widgets/theme_toggle.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentIdController = TextEditingController();

  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _studentIdFocus = FocusNode();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String _selectedDepartment = 'Computer Science';

  static const List<String> _departments = [
    'Computer Science',
    'Software Engineering',
    'Electrical Engineering',
    'Business Administration',
    'Mathematics',
    'Physics',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_refreshStrength);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_refreshStrength);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _studentIdController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _studentIdFocus.dispose();
    super.dispose();
  }

  void _refreshStrength() => setState(() {});

  double get _passwordStrength {
    final value = _passwordController.text;
    if (value.isEmpty) return 0;
    var score = value.length >= 6 ? 0.4 : 0.2;
    if (value.length >= 10) score += 0.3;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[0-9]').hasMatch(value)) {
      score += 0.3;
    }
    return score.clamp(0.0, 1.0);
  }

  Future<void> _signup() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account created — welcome to Connect!'),
      ),
    );

    final controller = ThemeScope.of(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => IndexDashboardScreen(
          isDarkMode: controller.isDark,
          onToggleTheme: controller.toggle,
        ),
      ),
      (route) => false,
    );
  }

  Widget _field({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextInputAction textInputAction = TextInputAction.next,
    List<String>? autofillHints,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Widget? suffixIcon,
    bool obscure = false,
    bool enabled = true,
    ValueChanged<String>? onSubmitted,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled && !_isLoading,
      obscureText: obscure,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      textCapitalization: textCapitalization,
      autocorrect: false,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        suffixIcon: suffixIcon,
      ),
      onFieldSubmitted: onSubmitted,
      validator: validator,
    );
  }

  Widget _passwordStrengthBar() {
    final strength = _passwordStrength;
    final label = strength >= 0.9
        ? 'Strong password'
        : strength >= 0.5
            ? 'Getting stronger'
            : 'Keep it coming';
    final color = strength >= 0.9
        ? AppColors.success
        : strength >= 0.5
            ? AppColors.warning
            : AppColors.danger;

    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 2, right: 2),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 250),
                tween: Tween(begin: 0, end: strength),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 5,
                  backgroundColor: context.isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ThemeScope.of(context);

    return Scaffold(
      body: AmbientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _RoundIconButton(
                          icon: Icons.arrow_back_rounded,
                          tooltip: 'Back to sign in',
                          onTap: () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        const ThemeToggle(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: BoxDecoration(
                        color: context.cardColor.withValues(
                          alpha: context.isDark ? 0.92 : 0.94,
                        ),
                        borderRadius: AppRadii.sheet,
                        border: Border.all(color: context.borderColor),
                        boxShadow: AppShadows.soft(context),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Center(
                              child: BrandMark(size: 52),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Create your account',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontSize: 26),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Join study circles, share notes and walk into exams prepared.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.5,
                                color: context.mutedText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            _field(
                              controller: _nameController,
                              focusNode: _nameFocus,
                              label: 'Full name',
                              hint: 'e.g. Alex Mercer',
                              icon: Icons.person_outline_rounded,
                              textCapitalization: TextCapitalization.words,
                              autofillHints: const [AutofillHints.name],
                              onSubmitted: (_) => _emailFocus.requestFocus(),
                              validator: (value) {
                                final name = value?.trim() ?? '';
                                if (name.isEmpty) {
                                  return 'Please enter your full name';
                                }
                                if (name.length < 2) {
                                  return 'Name must be at least 2 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _field(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              label: 'University email',
                              hint: 'you@university.edu',
                              icon: Icons.alternate_email_rounded,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              onSubmitted: (_) => _passwordFocus.requestFocus(),
                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (email.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(email)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _field(
                              controller: _passwordController,
                              focusNode: _passwordFocus,
                              label: 'Password',
                              hint: 'At least 6 characters',
                              icon: Icons.lock_outline_rounded,
                              obscure: _obscurePassword,
                              keyboardType: TextInputType.visiblePassword,
                              autofillHints: const [AutofillHints.newPassword],
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 20,
                                ),
                              ),
                              onSubmitted: (_) =>
                                  _studentIdFocus.requestFocus(),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please choose a password';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters';
                                }
                                return null;
                              },
                            ),
                            _passwordStrengthBar(),
                            const SizedBox(height: AppSpacing.md),
                            _field(
                              controller: _studentIdController,
                              focusNode: _studentIdFocus,
                              label: 'Student ID',
                              hint: 'e.g. 65084',
                              icon: Icons.badge_outlined,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) =>
                                  FocusScope.of(context).unfocus(),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your student ID';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedDepartment,
                              isExpanded: true,
                              menuMaxHeight: 300,
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              icon: const Icon(Icons.expand_more_rounded),
                              decoration: const InputDecoration(
                                labelText: 'Department',
                                prefixIcon:
                                    Icon(Icons.school_outlined, size: 20),
                              ),
                              items: _departments
                                  .map(
                                    (department) => DropdownMenuItem<String>(
                                      value: department,
                                      child: Text(
                                        department,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedDepartment = value);
                                }
                              },
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            GradientButton(
                              label: 'Create account',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: _isLoading,
                              onPressed: _isLoading ? null : _signup,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'By continuing you agree to keep study spaces kind and inclusive.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.4,
                                color: context.mutedText,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Already have an account?',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: context.mutedText,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    FocusScope.of(context).unfocus();
                                    Navigator.of(context).maybePop();
                                  },
                                  child: const Text('Sign in'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextButton.icon(
                      onPressed: controller.toggle,
                      icon: Icon(
                        controller.isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 16,
                      ),
                      label: Text(
                        controller.isDark
                            ? 'Switch to light mode'
                            : 'Switch to dark mode',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: context.subtleFill,
            shape: BoxShape.circle,
            border: Border.all(color: context.borderColor),
          ),
          child: Icon(icon, size: 19, color: context.titleColor),
        ),
      ),
    );
  }
}
