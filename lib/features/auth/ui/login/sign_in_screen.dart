// lib/features/auth/ui/sign_in_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/config/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/common/custom_button.dart';
import '../../../../shared/widgets/forms/cnic_input_field.dart';
import '../../../../shared/widgets/common/otp_verification_dialog.dart';
import '../../state/auth_providers.dart';
import '../widgets/auth_layout.dart';
import '../widgets/form_label.dart';

class SignInScreen extends ConsumerStatefulWidget {
  final String? userType; // 'donor' or 'recipient'

  const SignInScreen({
    Key? key,
    this.userType,
  }) : super(key: key);

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final TextEditingController _cnicController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  late String _selectedUserType;

  @override
  void initState() {
    super.initState();
    // Default to 'recipient' if not provided
    _selectedUserType = widget.userType ?? 'recipient';

    // Clear any previous auth errors
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authNotifierProvider.notifier).clearError();
    });
  }

  @override
  void dispose() {
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Hide keyboard
    FocusScope.of(context).unfocus();

    // Get CNIC (remove dashes if any)
    final cnic = _cnicController.text.replaceAll('-', '').trim();

    // Call login API
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final success = await authNotifier.login(cnic: cnic);

    if (!mounted) return;

    if (success) {
      // Get login response data
      final isOtpRequired = ref.read(isOtpRequiredProvider);
      final otpCode = ref.read(otpCodeProvider);
      final loginCnic = ref.read(loginCnicProvider);

      if (isOtpRequired) {
        // Show OTP verification dialog
        _showOtpDialog(
          cnic: loginCnic,
          otpCode: otpCode, // Pass for testing/auto-fill
        );
      } else {
        // Direct login success (no OTP required)
        _showSuccessMessage('Login successful!');
        _navigateToDashboard();
      }
    } else {
      // Show error message
      final error = ref.read(authErrorProvider);
      _showErrorMessage(error ?? 'Login failed. Please try again.');
    }
  }

  void _showOtpDialog({
    required String cnic,
    required String otpCode,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => OtpVerificationDialog(
        phoneNumber: 'CNIC: ${_formatCnic(cnic)}', // Show formatted CNIC
        onVerified: () {
          Navigator.of(context).pop(); // Close dialog
          _showSuccessMessage('OTP verified successfully!');
          _navigateToDashboard();
        },
        onResend: () async {
          // Call login API again to resend OTP
          final authNotifier = ref.read(authNotifierProvider.notifier);
          final success = await authNotifier.login(cnic: cnic);

          if (mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('OTP resent successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            } else {
              final error = ref.read(authErrorProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(error ?? 'Failed to resend OTP'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        },
        // Optional: Pass OTP for testing (remove in production)
        // You can add this to your OtpVerificationDialog if it supports auto-fill
        // expectedOtp: otpCode,
      ),
    );
  }

  void _navigateToDashboard() {
    // Navigate to appropriate dashboard based on user type
    if (_selectedUserType == 'donor') {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.donorDashboard,
            (route) => false,
      );
    } else {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.recipientDashboard,
            (route) => false,
      );
    }
  }

  void _showSuccessMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  String _formatCnic(String cnic) {
    // Format CNIC as XXXXX-XXXXXXX-X
    if (cnic.length == 13) {
      return '${cnic.substring(0, 5)}-${cnic.substring(5, 12)}-${cnic.substring(12)}';
    }
    return cnic;
  }

  @override
  Widget build(BuildContext context) {
    // Watch loading state from provider
    final isLoading = ref.watch(isAuthLoadingProvider);
    final hasError = ref.watch(hasAuthErrorProvider);
    final errorMessage = ref.watch(authErrorProvider);

    return AuthLayout(
      title: 'Sign in to continue',
      subtitle: 'Enter your CNIC to continue',
      formContent: Form(
        key: _formKey,
        child: Column(
          children: [
            const SizedBox(height: 16),

            // CNIC Input
            const FormLabel(text: 'CNIC Number'),
            CnicInputField(
              controller: _cnicController,
              enabled: !isLoading, // Disable during loading
            ),

            const SizedBox(height: 16),

            // Error Message Display
            if (hasError && errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        errorMessage,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    // Clear error button
                    InkWell(
                      onTap: () {
                        ref.read(authNotifierProvider.notifier).clearError();
                      },
                      child: Icon(
                        Icons.close,
                        color: Colors.red.shade700,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // Continue Button
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.85,
              child: CustomButton(
                text: 'Continue',
                onPressed: isLoading ? null : _handleContinue,
                backgroundColor: AppColors.backgroundDarkLeaf,
                textColor: Colors.white,
                height: 54,
                borderRadius: 25,
                isLoading: isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}