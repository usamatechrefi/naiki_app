import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_routes.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/common/custom_button.dart';
import '../../../../shared/widgets/forms/image_picker_component.dart';
import '../../../../shared/widgets/forms/phone_input_field.dart';
import '../../../../shared/widgets/forms/cnic_input_field.dart';
import '../../../../shared/widgets/common/custom_text_field.dart';
import '../../../../shared/widgets/forms/dropdown_input_field.dart';
import '../../../../shared/widgets/common/otp_verification_dialog.dart';
import '../widgets/auth_layout.dart';
import '../widgets/form_label.dart';
import '../../state/auth_providers.dart';
import '../../state/auth_notifier.dart';
import '../../../../features/common/state/sources_of_income_provider.dart';

class DonorSignupScreen extends ConsumerStatefulWidget {
  const DonorSignupScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DonorSignupScreen> createState() => _DonorSignupScreenState();
}

class _DonorSignupScreenState extends ConsumerState<DonorSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnicController = TextEditingController();
  final _sourceOfIncomeController = TextEditingController();

  // CNIC Images State
  File? _cnicFrontImage;
  File? _cnicBackImage;
  File? _selfieImage;
  String? _cnicFrontError;
  String? _cnicBackError;
  String? _selfieError;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cnicController.dispose();
    _sourceOfIncomeController.dispose();
    super.dispose();
  }

  bool _validateImages() {
    final frontError = Validators.validateImage(_cnicFrontImage, fieldName: 'CNIC Front');
    final backError = Validators.validateImage(_cnicBackImage, fieldName: 'CNIC Back');
    final selfieError = Validators.validateImage(_selfieImage, fieldName: 'Selfie');

    setState(() {
      _cnicFrontError = frontError;
      _cnicBackError = backError;
      _selfieError = selfieError;
    });

    return frontError == null && backError == null && selfieError == null;
  }

  void _handleSignUp() async {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final areImagesValid = _validateImages();

    if (isFormValid && areImagesValid) {
      // Trigger Signup via Provider
      final success = await ref.read(authNotifierProvider.notifier).signupDonor(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        cnic: _cnicController.text.trim(),
        sourceOfIncome: _sourceOfIncomeController.text.trim(),
        cnicFront: _cnicFrontImage!,
        cnicBack: _cnicBackImage!,
        selfie: _selfieImage!,
      );

      if (!mounted) return;

      if (success) {
        // Check if OTP is required
        final isOtpRequired = ref.read(isOtpRequiredForSignupProvider);

        if (isOtpRequired) {
          final otpCode = ref.read(signupOtpCodeProvider);
          final cnic = ref.read(signupCnicProvider);

          _showOtpDialog(
            phoneNumber: '+92 ${_phoneController.text}',
            cnic: cnic,
            otpCode: otpCode,
          );
        } else {
          // Direct signup success (no OTP required)
          _navigateToDashboard();
        }
      }
    }
  }

  void _showOtpDialog({
    required String phoneNumber,
    required String cnic,
    required String otpCode,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => OtpVerificationDialog(
        phoneNumber: phoneNumber,
        cnic: cnic, // Passed the required CNIC
        onVerified: () {
          Navigator.of(context).pop(); // Close dialog
          _showSuccessMessage('Signup successful!');
          _navigateToDashboard();
        },
        onResend: () async {
          // Re-trigger signup to resend OTP
          if (_cnicFrontImage == null || _cnicBackImage == null || _selfieImage == null) return;
          
          final success = await ref.read(authNotifierProvider.notifier).signupDonor(
            fullName: _fullNameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            cnic: _cnicController.text.trim(),
            sourceOfIncome: _sourceOfIncomeController.text.trim(),
            cnicFront: _cnicFrontImage!,
            cnicBack: _cnicBackImage!,
            selfie: _selfieImage!,
          );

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
      // 3. Fallback: If role is still loading or missing (signup flow usually doesn't return role immediately until OTP verify,
      // but here we are AFTER OTP verify), default to Donor route as safe fallback or error.
      // Since this is Donor Signup screen, we can safely default to Donor Dashboard if API response is somehow ambiguous.
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.donorDashboard,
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

  @override
  Widget build(BuildContext context) {
    // Listen for Auth State changes
    ref.listen<AuthState>(authNotifierProvider, (previous, next) {
      if (next.error != null) {
        _showErrorMessage(next.error!);
      }
    });

    final authState = ref.watch(authNotifierProvider);

    return AuthLayout(
      title: 'Donor Sign Up',
      subtitle: "Join us to make a difference",
      formContent: Form(
        key: _formKey,
        child: Column(
          children: [
            // SIGN IN LINK
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Already have an account? ",
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.signIn);
                  },
                  child: Text(
                    'Sign in',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.backgroundDarkLeaf,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // FULL NAME
            const FormLabel(text: 'Full Name', isRequired: true),
            CustomTextField(
              controller: _fullNameController,
              hintText: 'Enter your full name',
              validator: Validators.validateFullName,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 20),

            // EMAIL ADDRESS
            const FormLabel(text: 'Email Address', isRequired: true),
            CustomTextField(
              controller: _emailController,
              hintText: 'Enter your email',
              keyboardType: TextInputType.emailAddress,
              textCapitalization: TextCapitalization.none,
              validator: Validators.validateEmail,
            ),
            const SizedBox(height: 20),

            // PHONE NUMBER
            const FormLabel(text: 'Phone Number', isRequired: true),
            PhoneInputField(
              controller: _phoneController,
            ),
            const SizedBox(height: 20),

            // CNIC
            const FormLabel(text: 'CNIC Number', isRequired: true),
            CnicInputField(
              controller: _cnicController,
            ),
            const SizedBox(height: 20),

            // SOURCE OF INCOME
            const FormLabel(text: 'Source of Income', isRequired: true),
            Consumer(
              builder: (context, ref, child) {
                final incomeState = ref.watch(sourcesOfIncomeProvider);

                // Fetch data if not loaded
                if (incomeState.items.isEmpty && !incomeState.isLoading && incomeState.error == null) {
                  Future.microtask(() => ref.read(sourcesOfIncomeProvider.notifier).fetchSourcesOfIncome());
                }

                return DropdownInputField<int>(
                   hintText: incomeState.isLoading ? 'Loading...' : 'Select Source of Income',
                   items: incomeState.items.map((item) {
                     return DropdownMenuItem<int>(
                       value: item.id,
                       child: Text(item.label),
                     );
                   }).toList(),
                   onChanged: (value) {
                     if (value != null) {
                        _sourceOfIncomeController.text = value.toString();
                     }
                   },
                   validator: (val) => Validators.validateRequired(val?.toString(), fieldName: 'Source of income'),
                );
              },
            ),
            const SizedBox(height: 20),

            // SELFIE IMAGE
            const FormLabel(text: 'Upload Selfie', isRequired: true),
            const SizedBox(height: AppDimensions.marginSM),

            ImagePickerComponent(
              label: 'Tap to upload Selfie',
              selectedImage: _selfieImage,
              onImageSelected: (file) {
                setState(() {
                  _selfieImage = file;
                  _selfieError = null;
                });
              },
              errorText: _selfieError,
              style: ImagePickerStyle.standard,
            ),

            const SizedBox(height: 20),

            // CNIC FRONT IMAGE
            const FormLabel(text: 'Upload CNIC Front', isRequired: true),
            const SizedBox(height: AppDimensions.marginSM),

            ImagePickerComponent(
              label: 'Tap to upload Front Side',
              selectedImage: _cnicFrontImage,
              onImageSelected: (file) {
                setState(() {
                  _cnicFrontImage = file;
                  _cnicFrontError = null;
                });
              },
              errorText: _cnicFrontError,
              style: ImagePickerStyle.standard,
            ),

            const SizedBox(height: 20),

            // CNIC BACK IMAGE
            const FormLabel(text: 'Upload CNIC Back', isRequired: true),
            const SizedBox(height: AppDimensions.marginSM),

            ImagePickerComponent(
              label: 'Tap to upload Back Side',
              selectedImage: _cnicBackImage,
              onImageSelected: (file) {
                setState(() {
                  _cnicBackImage = file;
                  _cnicBackError = null;
                });
              },
              errorText: _cnicBackError,
              style: ImagePickerStyle.standard,
            ),

            const SizedBox(height: 40),

            // SIGN UP BUTTON
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.85,
              child: CustomButton(
                text: authState.isLoading ? 'Signing Up...' : 'Sign Up',
                onPressed: authState.isLoading ? null : _handleSignUp,
                backgroundColor: AppColors.backgroundDarkLeaf,
                textColor: AppColors.textOnWhite,
                borderRadius: 25,
                height: 56,
                isLoading: authState.isLoading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}