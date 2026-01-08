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

// ROLE: UI (Smart Widget)
// RESPONSIBILITY: Handles user login input and navigation.
// LOGIC: Uses AuthNotifier for API calls. OTP and Navigation logic is handled here as UI side-effects.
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

    // TRIGGER: Call login method on notifier
    final authNotifier = ref.read(authNotifierProvider.notifier);
    // PATTERN: Using async/await result for immediate UI feedback (Dialog/Navigation)
    // This is valid when the action (Navigation) is strictly tied to the UI context.
    final success = await authNotifier.login(cnic: cnic);

    if (!mounted) return;

    if (success) {
      // Get login response data
      final isOtpRequired = ref.read(isOtpRequiredForLoginProvider);
      final otpCode = ref.read(loginOtpCodeProvider);
      final loginCnic = ref.read(loginCnicProvider);

      if (isOtpRequired) {
        // Show OTP verification dialog
        _showOtpDialog(
          cnic: loginCnic,
          phoneNumber: ref.read(loginPhoneProvider),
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
    required String phoneNumber,
    required String otpCode,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => OtpVerificationDialog(
        phoneNumber: phoneNumber.isNotEmpty ? phoneNumber : 'your registered phone number', // Show dynamic phone or fallback
        cnic: cnic, // Passed the required CNIC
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
              _showSuccessMessage('OTP resent successfully');
            } else {
              final error = ref.read(authErrorProvider);
              _showErrorMessage(error ?? 'Failed to resend OTP');
            }
          }
        },
        // Optional: Pass OTP for testing (remove in production)
        // expectedOtp: otpCode,
      ),
    );
  }

  void _navigateToDashboard() {
    // 1. Check strict role from API response first (Best Practice)
    final userRole = ref.read(loggedInUserRoleProvider);

    // 2. Navigate based on role
    if (userRole == 'Donor') {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.donorDashboard,
            (route) => false,
      );
    } else if (userRole == 'Recipient') {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.recipientDashboard,
            (route) => false,
      );
    } else {
      // 3. Fallback: If role is missing (signup flow might not have it yet inside this variable depending on flow),
      // we fall back to the user selection passed to this screen.
      // Ideally, signup response should also return role, or we trust the API Verification response.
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