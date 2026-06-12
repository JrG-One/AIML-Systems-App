import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../../../core/widgets/gradient_button.dart';
import '../providers/auth_provider.dart';

/// Simple password-reset screen.
///
/// Sends a Firebase password-reset email to the user's address.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider =
        Provider.of<AuthProvider>(context, listen: false);
    final success =
        await authProvider.sendPasswordReset(_emailController.text.trim());

    if (mounted) {
      if (success) {
        setState(() => _emailSent = true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage ?? 'Failed to send reset email',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(color: AppColors.background),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppSpacing.xl),
                    _buildBackButton(),
                    const SizedBox(height: AppSpacing.xxxl),
                    _buildIcon(),
                    const SizedBox(height: AppSpacing.lg),
                    _buildHeader(),
                    const SizedBox(height: AppSpacing.xl),
                    _emailSent ? _buildSuccessCard() : _buildResetForm(),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.glassFill,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.glassBorder, width: 0.5),
          ),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      height: 72,
      width: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          colors: AppColors.accentGradient,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonOrangeGlow,
            blurRadius: 24,
            spreadRadius: 2,
          )
        ],
      ),
      child: Icon(
        _emailSent ? Icons.mark_email_read_rounded : Icons.lock_reset_rounded,
        color: AppColors.background,
        size: 32,
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Text(
          _emailSent ? 'Check Your Email' : 'Reset Password',
          style: AppTextStyles.headlineLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          _emailSent
              ? 'We\'ve sent a reset link to your email.'
              : 'Enter your email to receive a password reset link.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildResetForm() {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        final isLoading = auth.status == AuthStatus.loading;

        return GlassCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                GlassTextField(
                  controller: _emailController,
                  label: 'Email',
                  hint: 'you@university.edu',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Email is required';
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                GradientButton(
                  text: 'Send Reset Link',
                  gradient: AppColors.accentGradient,
                  onPressed: isLoading ? null : _handleReset,
                  isLoading: isLoading,
                  icon: Icons.send_rounded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuccessCard() {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      borderColor: AppColors.success.withValues(alpha: 0.4),
      child: Column(
        children: [
          Icon(Icons.check_circle_outline, color: AppColors.success, size: 48),
          const SizedBox(height: AppSpacing.md),
          Text(
            'A password reset link has been sent to:',
            style: AppTextStyles.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _emailController.text,
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.neonCyan,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          GradientButton(
            text: 'Back to Sign In',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
