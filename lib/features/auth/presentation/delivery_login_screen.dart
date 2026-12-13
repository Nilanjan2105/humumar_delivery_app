import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/custom_input.dart';
import '../../../shared/widgets/delivery_rider_illustration.dart';
import '../../../shared/widgets/humumar_header.dart';
import '../../../shared/widgets/password_input.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../delivery/presentation/providers/delivery_provider.dart';

class DeliveryLoginScreen extends ConsumerStatefulWidget {
  const DeliveryLoginScreen({super.key});

  @override
  ConsumerState<DeliveryLoginScreen> createState() =>
      _DeliveryLoginScreenState();
}

class _DeliveryLoginScreenState extends ConsumerState<DeliveryLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mobileCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _mobileCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    ref.read(deliveryPartnerProvider.notifier).login(
          mobile: _mobileCtrl.text.trim(),
          rememberMe: _rememberMe,
        );

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Logged in! Ready to deliver with Humumar.'),
        backgroundColor: AppColors.emeraldGreen,
        duration: Duration(seconds: 1),
      ),
    );
    context.go('/profile');
  }

  void _showOtpRecoverySheet({required bool isForgotPassword}) {
    final phoneCtrl = TextEditingController(text: _mobileCtrl.text);
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    bool otpSent = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isForgotPassword
                          ? Icons.lock_reset_rounded
                          : Icons.sms_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isForgotPassword
                          ? 'OTP Password Recovery'
                          : 'Continue with OTP',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  otpSent
                      ? 'Enter the 6-digit OTP sent to +91 ${phoneCtrl.text.isEmpty ? "9876543210" : phoneCtrl.text}.'
                      : 'Enter your registered 10-digit mobile number to receive a one-time verification code.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 16),
                if (!otpSent)
                  MobileNumberInput(controller: phoneCtrl)
                else ...[
                  CustomInput(
                    label: 'Verification OTP',
                    hintText: 'Enter 6-digit OTP (e.g. 123456)',
                    prefixIcon: Icons.pin_outlined,
                    controller: otpCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                  ),
                  if (isForgotPassword) ...[
                    const SizedBox(height: 12),
                    PasswordInput(
                      label: 'New Password',
                      hintText: 'Min. 8 characters',
                      controller: newPassCtrl,
                    ),
                  ],
                ],
                const SizedBox(height: 18),
                PrimaryButton(
                  label: !otpSent
                      ? 'Send OTP'
                      : isForgotPassword
                          ? 'Reset Password'
                          : 'Verify & Login',
                  onPressed: () {
                    if (!otpSent) {
                      setSheetState(() => otpSent = true);
                    } else {
                      Navigator.of(sheetCtx).pop();
                      if (isForgotPassword) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Password updated successfully! Please log in.',
                            ),
                            backgroundColor: AppColors.emeraldGreen,
                          ),
                        );
                      } else {
                        ref.read(deliveryPartnerProvider.notifier).login(
                              mobile: phoneCtrl.text.trim(),
                              rememberMe: _rememberMe,
                            );
                        context.go('/profile');
                      }
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Curved Crimson Header with Yellow HUMUMAR + DELIVERY PARTNER badge
            const HumumarHeader(subtitle: 'Deliver More, Earn More'),

            // Scooter Rider + Route Pin Illustration
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: SizedBox(
                width: 265,
                height: 132,
                child: DeliveryRiderIllustration(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      'Welcome Back!',
                      textAlign: TextAlign.center,
                      style:
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Log in to continue your delivery journey.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 22),

                    // Mobile Number (+91)
                    MobileNumberInput(
                      controller: _mobileCtrl,
                      isRequired: false,
                      validator: (v) {
                        final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                        if (digits.length != 10) {
                          return 'Enter a valid 10-digit mobile number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Password with visibility toggle
                    PasswordInput(
                      label: 'Password',
                      hintText: 'Enter your password',
                      controller: _passwordCtrl,
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // Remember me & Forgot Password
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: InkWell(
                            onTap: () =>
                                setState(() => _rememberMe = !_rememberMe),
                            borderRadius: AppDimensions.roundedSm,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: Checkbox(
                                    value: _rememberMe,
                                    activeColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    onChanged: (val) => setState(
                                      () => _rememberMe = val ?? true,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Remember me',
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () =>
                              _showOtpRecoverySheet(isForgotPassword: true),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            minimumSize: const Size(44, 36),
                          ),
                          child: Text(
                            'Forgot password?',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Full-width Crimson Login Button
                    PrimaryButton(
                      label: 'Login',
                      trailingIcon: Icons.arrow_forward_rounded,
                      isLoading: _isLoading,
                      onPressed: _handleLogin,
                    ),
                    const SizedBox(height: 16),

                    // OR Divider
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Outlined Continue with OTP button
                    SecondaryButton(
                      label: 'Continue with OTP',
                      leadingIcon: Icons.sms_outlined,
                      onPressed: () =>
                          _showOtpRecoverySheet(isForgotPassword: false),
                    ),
                    const SizedBox(height: 14),

                    // Demo Rider Shortcut Pill
                    InkWell(
                      onTap: () {
                        setState(() {
                          _mobileCtrl.text = '9876543210';
                          _passwordCtrl.text = '12345678';
                        });
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Demo rider credentials filled'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      borderRadius: AppDimensions.roundedFull,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: AppDimensions.roundedFull,
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.key_rounded,
                              size: 14,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Demo rider: 9876543210 / 12345678',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Create Account Link
                    TextButton(
                      onPressed: () => context.go('/register'),
                      child: Text.rich(
                        TextSpan(
                          text: 'New to Humumar? ',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                          children: const [
                            TextSpan(
                              text: 'Create Account',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
