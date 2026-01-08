
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/dimensions.dart';
import '../../../core/constants/text_styles.dart';

class ErrorStateWidget extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  final String title;
  final String retryText;
  final bool isSmall;

  const ErrorStateWidget({
    Key? key,
    required this.error,
    required this.onRetry,
    this.title = 'Something went wrong',
    this.retryText = 'Try Again',
    this.isSmall = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: isSmall ? 32 : 48,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: isSmall 
                  ? AppTextStyles.titleMedium.copyWith(color: AppColors.textBlack)
                  : AppTextStyles.titleLarge.copyWith(color: AppColors.textBlack),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.backgroundDarkLeaf,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmall ? 16 : 24,
                  vertical: isSmall ? 8 : 12,
                ),
              ),
              child: Text(
                retryText,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
