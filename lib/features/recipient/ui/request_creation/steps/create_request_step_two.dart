import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/dimensions.dart';
import '../../../../../core/constants/text_styles.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../shared/widgets/common/custom_text_field.dart';
import '../../../../../shared/widgets/forms/custom_dropdown_field.dart';
import '../../../state/create_request_provider.dart';
import '../../../../common/state/bank_types_provider.dart';

class CreateRequestStepTwo extends ConsumerWidget {
  const CreateRequestStepTwo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(createRequestProvider);
    final notifier = ref.read(createRequestProvider.notifier);
    final bankTypesState = ref.watch(bankTypesProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Text(
            'Banking Information',
            style: AppTextStyles.headlineSmall.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.backgroundDarkLeaf,
            ),
          ),
          const SizedBox(height: AppDimensions.marginLG),

          // Bank Selection Label
          _buildFieldLabel('Bank Selection *'),
          const SizedBox(height: AppDimensions.marginMD),

          // Bank Dropdown (API-based)
          Consumer(
            builder: (context, ref, child) {
              // Fetch data if not loaded
              if (bankTypesState.items.isEmpty && !bankTypesState.isLoading && bankTypesState.error == null) {
                Future.microtask(() => ref.read(bankTypesProvider.notifier).fetchBankTypes());
              }

              // Build dropdown items from API data
              final dropdownItems = bankTypesState.items.map((item) => item.label).toList();

              return CustomDropdownField(
                value: state.bankName,
                items: dropdownItems,
                hintText: bankTypesState.isLoading ? 'Loading...' : 'Select Bank',
                onChanged: notifier.setBankName,
                backgroundColor: AppColors.surfaceVariant,
                borderRadius: AppDimensions.radiusLG,
                validator: (value) => Validators.validateRequired(value, fieldName: 'Bank'),
              );
            },
          ),

          const SizedBox(height: AppDimensions.marginLG),

          // Account / IBAN Number Label
          _buildFieldLabel('Account / IBAN Number *'),
          const SizedBox(height: AppDimensions.marginMD),

          // Account / IBAN Field
          CustomTextField(
            hintText: 'Enter Account Number or IBAN',
            keyboardType: TextInputType.text,
            backgroundColor: AppColors.surfaceVariant,
            borderRadius: AppDimensions.radiusLG,
            textColor: AppColors.textBlack,
            hintColor: AppColors.textSecondary.withAlpha(153), // 0.6 opacity
            onChanged: notifier.setAccountNumber, // Using accountNumber field for this combined input
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter Account Number or IBAN';
              }
              // Check if it looks like an IBAN (starts with PK)
              if (value.trim().toUpperCase().startsWith('PK')) {
                return Validators.validateIBAN(value);
              } else {
                // Otherwise validate as Account Number
                return Validators.validateAccountNumber(value);
              }
            },
          ),

          const SizedBox(height: AppDimensions.marginLG),

          // Amount Needed Label
          _buildFieldLabel('Amount Needed (PKR) *'),
          const SizedBox(height: AppDimensions.marginMD),

          // Amount Field
          CustomTextField(
            hintText: 'Enter amount',
            keyboardType: TextInputType.number,
            backgroundColor: AppColors.surfaceVariant,
            borderRadius: AppDimensions.radiusLG,
            textColor: AppColors.textBlack,
            hintColor: AppColors.textSecondary.withAlpha(153), // 0.6 opacity
            onChanged: notifier.setAmount,
            validator: (value) => Validators.validateNumeric(value, fieldName: 'Amount'),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    final bool isRequired = text.endsWith('*');
    final String labelDisplay = isRequired ? text.substring(0, text.length - 1).trim() : text;

    return RichText(
      text: TextSpan(
        text: labelDisplay,
        style: AppTextStyles.labelLarge.copyWith(
          color: AppColors.textBlack,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.error, // Red asterisk
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }
}
