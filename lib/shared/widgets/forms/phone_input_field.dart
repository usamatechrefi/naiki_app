import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/constants/dimensions.dart';
import '../../../../core/utils/validators.dart';
import '../common/custom_text_field.dart';

class PhoneInputField extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String? hintText;
  final FormFieldValidator<String>? validator;
  final EdgeInsetsGeometry? margin;

  const PhoneInputField({
    Key? key,
    required this.controller,
    this.label,
    this.hintText = '3xxxxxxxxx',
    this.validator,
    this.margin,
  }) : super(key: key);

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  final GlobalKey<FormFieldState<String>> _fieldKey = GlobalKey<FormFieldState<String>>();

  @override
  void initState() {
    super.initState();
    // Listen to controller changes to keep FormField state in sync
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    if (_fieldKey.currentState != null) {
      if (_fieldKey.currentState!.value != widget.controller.text) {
        _fieldKey.currentState!.didChange(widget.controller.text);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: _fieldKey,
      validator: widget.validator ?? Validators.validatePhoneNumber,
      initialValue: widget.controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: widget.margin ?? const EdgeInsets.symmetric(vertical: 0),
              decoration: BoxDecoration(
                color: AppColors.textOnWhite,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                border: Border.all(
                  color: state.hasError
                      ? AppColors.error
                      : AppColors.backgroundDarkLeaf,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: AppDimensions.paddingLG,
                      vertical: AppDimensions.paddingSM,
                    ),
                    child: Text(
                      '+92',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.backgroundDarkLeaf,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(
                    child: CustomTextField(
                      controller: widget.controller,
                      hintText: widget.hintText,
                      keyboardType: TextInputType.phone,
                      backgroundColor: AppColors.textOnWhite,
                      textColor: AppColors.backgroundDarkLeaf,
                      hintColor: AppColors.textSecondary.withOpacity(0.6),
                      borderColor: AppColors.textOnWhite,
                      borderRadius: AppDimensions.radiusMD,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingSM,
                        vertical: AppDimensions.paddingMD,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(10),
                      ],
                      // We rely on the controller listener to update state
                      // But we disable the inner validator
                      validator: null,
                    ),
                  ),
                ],
              ),
            ),
            if (state.hasError)
              Padding(
                padding: EdgeInsets.only(
                  top: 4,
                  left: AppDimensions.paddingMD,
                ),
                child: Text(
                  state.errorText!,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
