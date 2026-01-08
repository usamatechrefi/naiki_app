import 'package:flutter/material.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/text_styles.dart';
import '../../../../../core/constants/dimensions.dart';
import '../../../../../shared/widgets/common/custom_button.dart';
import '../../../../../shared/widgets/common/expandable_text.dart';

class RecipientCardWidget extends StatefulWidget {
  final String name;
  final String location;
  final String requestTitle;
  final double progress;
  final int currentAmount;
  final int targetAmount;
  final bool isVerified;
  final VoidCallback onDonatePressed;
  final String? bankName;
  final String? accountNumber;
  final String buttonText;
  final bool isLoading;

  const RecipientCardWidget({
    Key? key,
    required this.name,
    this.location = '',
    required this.requestTitle,
    required this.progress,
    required this.currentAmount,
    required this.targetAmount,
    this.isVerified = false,
    required this.onDonatePressed,
    this.bankName,
    this.accountNumber,
    this.buttonText = 'Donate Now',
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<RecipientCardWidget> createState() => _RecipientCardWidgetState();
}

class _RecipientCardWidgetState extends State<RecipientCardWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundLightOliveLightest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMD + 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            Row(
              children: [
                // Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundDarkLeaf.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppColors.backgroundDarkLeaf,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                // Name and Location
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              widget.name,
                              style: AppTextStyles.titleMedium.copyWith(
                                color: AppColors.textBlack,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Request Title (Expandable Story/Description)
            ExpandableText(
              text: widget.requestTitle,
              maxLines: 2,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textBlack,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 14),

            // Progress Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progress',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Flexible(
                  child: Text(
                    'PKR ${_formatAmount(widget.currentAmount)}/${_formatAmount(widget.targetAmount)}',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: widget.progress,
                minHeight: 10,
                backgroundColor: AppColors.backgroundDarkLeaf.withOpacity(0.15),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.backgroundDarkLeaf,
                ),
              ),
            ),

            const SizedBox(height: 4),

            // Amount Needed Text
            Text(
              '${(widget.progress * 100).toInt()}% funded • PKR ${_formatAmount((widget.targetAmount - widget.currentAmount))} needed',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),

            // Banking Information Section
            if (widget.bankName != null && widget.accountNumber != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.backgroundDarkLeaf.withOpacity(0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.account_balance,
                          size: 14,
                          color: AppColors.backgroundDarkLeaf,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.bankName!,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textBlack,
                              fontWeight: FontWeight.w600,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.credit_card,
                          size: 14,
                          color: AppColors.backgroundDarkLeaf,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.accountNumber!,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            // Donate Button
            CustomButton(
              text: widget.buttonText,
              onTap: widget.onDonatePressed,
              isLoading: widget.isLoading,
              backgroundColor: AppColors.backgroundDarkLeaf,
              borderRadius: 21,
              height: 50,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]},',
    );
  }
}