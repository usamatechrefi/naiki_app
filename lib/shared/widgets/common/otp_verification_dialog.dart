import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../common/custom_button.dart';
import '../forms/otp_input_box.dart';
import '../../../features/auth/state/auth_providers.dart';

class OtpVerificationDialog extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String cnic; // Added CNIC for API call
  final VoidCallback onVerified;
  final VoidCallback onResend;
  final String? expectedOtp; // For testing/auto-fill

  const OtpVerificationDialog({
    Key? key,
    required this.phoneNumber,
    required this.cnic,
    required this.onVerified,
    required this.onResend,
    this.expectedOtp,
  }) : super(key: key);

  @override
  ConsumerState<OtpVerificationDialog> createState() => _OtpVerificationDialogState();
}

class _OtpVerificationDialogState extends ConsumerState<OtpVerificationDialog> {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  
  @override
  void initState() {
    super.initState();
    // Auto-fill OTP if provided (dev convenience)
    if (widget.expectedOtp != null && widget.expectedOtp!.length == 6) {
      for (int i = 0; i < 6; i++) {
        _otpControllers[i].text = widget.expectedOtp![i];
      }
    }
  }

  @override
  void dispose() {
    for (var c in _otpControllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    final otp = _otpControllers.map((c) => c.text).join();
    if (otp.length != 6) {
      _showError('Please enter complete 6-digit code');
      return;
    }

    // Call Provider
    final success = await ref.read(authNotifierProvider.notifier).verifyOtp(
      cnic: widget.cnic,
      otp: otp,
    );

    if (mounted) {
      if (success) {
        widget.onVerified();
      } else {
        final error = ref.read(authErrorProvider);
        _showError(error ?? 'Verification failed');
      }
    }
  }

  void _showError(String message) {
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isAuthLoadingProvider);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingXL),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLightOlive.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.backgroundDarkLeaf,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
    
              // Title
              Text(
                'Verification Code',
                style: AppTextStyles.headlineMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                ),
              ),
              const SizedBox(height: 8),
    
              // Subtitle
              Text(
                'Enter the 6-digit verification code sent to your phone number\n${widget.phoneNumber}',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
    
              // OTP Input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  6,
                  (index) => SizedBox(
                    width: 40,
                    child: OtpInputBox(
                      controller: _otpControllers[index],
                      focusNode: _focusNodes[index],
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          _focusNodes[index + 1].requestFocus();
                        }
                        if (value.isEmpty && index > 0) {
                          _focusNodes[index - 1].requestFocus();
                        }
                        // Auto-submit on last digit
                        if (value.isNotEmpty && index == 5) {
                          _otpControllers[5].selection = TextSelection.fromPosition(
                              TextPosition(offset: _otpControllers[5].text.length));
                          _handleVerify();
                        }
                      },
                      onBackspace: () {
                        if (index > 0 && _otpControllers[index].text.isEmpty) {
                           _focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
    
              // Verify Button
              CustomButton(
                text: 'Verify',
                onPressed: isLoading ? null : _handleVerify,
                backgroundColor: AppColors.backgroundDarkLeaf,
                textColor: Colors.white,
                borderRadius: 25,
                height: 50,
                isLoading: isLoading,
              ),
              const SizedBox(height: 20),
    
              // Resend Option
              TextButton(
                onPressed: isLoading ? null : widget.onResend,
                child: RichText(
                  text: TextSpan(
                    text: "Didn't receive code? ",
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: 'Resend',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.backgroundDarkLeaf,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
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
    );
  }
}
