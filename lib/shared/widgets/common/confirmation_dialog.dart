import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';
import 'custom_button.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final bool isDestructive;

  const ConfirmationDialog({
    Key? key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.isDestructive = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine primary accent color based on brand identity
    // For logout/destructive, we use the dark leaf theme to match branding
    final Color primaryAccent = isDestructive 
        ? AppColors.backgroundDarkLeaf 
        : AppColors.backgroundDarkLeaf;
    
    final Color backgroundAccent = isDestructive
        ? AppColors.backgroundLightOliveLightest
        : AppColors.backgroundLightOliveLightest;

    return Dialog(
      elevation: 0,
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingXL),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.paddingXL,
                AppDimensions.paddingXL,
                AppDimensions.paddingXL,
                AppDimensions.paddingLG,
              ),
              child: Column(
                children: [
                  // Branded Icon
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: backgroundAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        isDestructive ? Icons.logout_rounded : Icons.info_outline_rounded,
                        color: primaryAccent,
                        size: 36,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.marginLG),
        
                  // Title
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.headlineSmall.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textBlack,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.marginMD),
        
                  // Message
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.marginXL),
        
                  // Modern Button Layout
                  Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: CustomButton(
                          text: cancelText,
                          onPressed: () => Navigator.of(context).pop(false),
                          variant: ButtonVariant.text,
                          height: 54,
                          textColor: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.marginMD),
        
                      // Confirm Button
                      Expanded(
                        child: CustomButton(
                          text: confirmText,
                          onPressed: () => Navigator.of(context).pop(true),
                          variant: ButtonVariant.primary,
                          height: 54,
                          backgroundColor: primaryAccent,
                          borderRadius: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper function to show the dialog
Future<bool?> showConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
  bool isDestructive = false,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '',
    transitionDuration: const Duration(milliseconds: 250),
    pageBuilder: (context, anim1, anim2) {
      return ConfirmationDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        isDestructive: isDestructive,
      );
    },
    transitionBuilder: (context, anim1, anim2, child) {
      return ScaleTransition(
        scale: CurvedAnimation(
          parent: anim1,
          curve: Curves.easeOutBack,
        ),
        child: FadeTransition(
          opacity: anim1,
          child: child,
        ),
      );
    },
  );
}
