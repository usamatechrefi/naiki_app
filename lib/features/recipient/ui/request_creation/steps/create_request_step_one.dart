import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/dimensions.dart';
import '../../../../../core/constants/text_styles.dart';
import '../../../../../core/utils/validators.dart';
import '../../../../../shared/widgets/common/custom_text_field.dart';
import '../../../../../shared/widgets/forms/custom_dropdown_field.dart';
import '../../../../../shared/widgets/forms/image_picker_component.dart';
// import '../../../../../shared/widgets/forms/voice_recorder_component.dart';
import '../../../../../shared/widgets/forms/voice_recorder_component.dart';
// import '../../../../../shared/widgets/media/voice_recorder.dart';
import '../../../../../shared/widgets/media/voice_recorder.dart';
import '../../../state/create_request_provider.dart';
import '../../../../common/state/request_types_provider.dart';



// REFACTOR: Removed local selectedPhotosProvider to enforce single source of truth (CreateRequestProvider)


class CreateRequestStepOne extends ConsumerWidget {
  const CreateRequestStepOne({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(createRequestProvider);
    final notifier = ref.read(createRequestProvider.notifier);
    // Logic: Photos are now managed directly by the CreateRequestNotifier to ensure state consistency
    final requestTypesState = ref.watch(requestTypesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: Request Details
        _buildSectionCard(
          title: 'Request Details',
          children: [
            // Request Type Label
            _buildFieldLabel('Request Type *'),
            const SizedBox(height: AppDimensions.marginMD),

            // Request Type Dropdown (API-based)
            Consumer(
              builder: (context, ref, child) {
                // Fetch data if not loaded
                if (requestTypesState.items.isEmpty && !requestTypesState.isLoading && requestTypesState.error == null) {
                  Future.microtask(() => ref.read(requestTypesProvider.notifier).fetchRequestTypes());
                }

                // Build dropdown items from API data
                final dropdownItems = requestTypesState.items.map((item) => item.label).toList();

                return CustomDropdownField(
                  value: state.requestType,
                  items: dropdownItems,
                  hintText: requestTypesState.isLoading ? 'Loading...' : 'Select request type',
                  onChanged: notifier.setRequestType,
                  backgroundColor: AppColors.surfaceVariant,
                  borderRadius: AppDimensions.radiusLG,
                  validator: (value) => Validators.validateRequired(value, fieldName: 'Request Type'),
                );
              },
            ),

            const SizedBox(height: AppDimensions.marginLG),

            // Explain your need Label
            _buildFieldLabel('Explain your need *'),
            const SizedBox(height: 6),

            Text(
              'Please provide 200-500 words',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: AppDimensions.marginMD),

            // Description Field
            CustomTextField(
              hintText: 'Write your story here...',
              maxLines: 8,
              backgroundColor: AppColors.surfaceVariant,
              borderRadius: AppDimensions.radiusLG,
              textColor: AppColors.textBlack,
              hintColor: AppColors.textSecondary.withAlpha(153), // 0.6 opacity
              textCapitalization: TextCapitalization.sentences,
              onChanged: notifier.setDescription,
              validator: (value) {
                final wordCount = value?.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length ?? 0;
                return Validators.validateStory(value, wordCount);
              },
            ),
          ],
        ),

        const SizedBox(height: 16), // Reduced from marginLG

        // Section 2: Supporting Documents
        _buildSectionCard(
          title: 'Supporting Documents',
          children: [
            // Voice Message Upload (Optional)
            VoiceRecorderComponent(
              existingVoicePath: state.voiceMessagePath,
              onRecordingComplete: (path) => notifier.setVoiceMessage(path),
              onDelete: () => notifier.setVoiceMessage(null),
            ),

            if (state.selectedRequestType?.children != null && state.selectedRequestType!.children!.isNotEmpty) ...[
              const SizedBox(height: 12), // Reduced spacing
              Text(
                'Required Documents',
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.backgroundDarkLeaf,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppDimensions.marginMD),
              ...state.selectedRequestType!.children!.map((docType) {
                final currentPath = state.selectedDocuments[docType.id];
                
                // Each required document gets its own field based on its documentTypeId (docType.id)
                // We use keys derived from both request type and document ID to ensure fresh rebuilt
                return Padding(
                  key: ValueKey('doc_field_${state.requestType}_${docType.id}'),
                  padding: const EdgeInsets.only(bottom: AppDimensions.marginMD), // Reduced from marginLG
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('${docType.label} *'),
                      const SizedBox(height: 8), // Reduced from marginMD
                      ImagePickerComponent(
                        key: ValueKey('picker_${state.requestType}_${docType.id}_${currentPath ?? 'none'}'),
                        label: 'Tap to upload ${docType.label}',
                        selectedImage: currentPath != null ? File(currentPath) : null,
                        allowMultiple: false, 
                        style: ImagePickerStyle.compact,
                        errorText: state.documentErrors[docType.id], // Show validation error
                        onImageSelected: (file) {
                          notifier.setDocument(docType.id, file?.path);
                        },
                      ),
                    ],
                  ),
                );
              }),
            ] else if (state.requestType != null) ...[
              // Fallback for types without specific documents if any
              const SizedBox(height: AppDimensions.marginMD),
              _buildFieldLabel('Additional Photos (optional)'),
              const SizedBox(height: AppDimensions.marginMD),
              ImagePickerComponent(
                label: 'Tap to upload photos',
                // Logic: Convert path strings to File objects for display
                selectedImages: state.additionalPhotos.map((path) => File(path)).toList(),
                allowMultiple: true,
                style: ImagePickerStyle.compact,
                onImagesSelected: (files) {
                  // Action: Update the main state directly
                  notifier.setPhotos(files.map((e) => e.path).toList());
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingLG,
        vertical: AppDimensions.paddingMD, // Reduced from paddingLG
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), // Slightly smaller radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10), // More subtle shadow
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.headlineSmall.copyWith(
              fontSize: 17, // Slightly smaller
              fontWeight: FontWeight.w700,
              color: AppColors.backgroundDarkLeaf,
            ),
          ),
          const SizedBox(height: AppDimensions.marginMD), // Reduced from marginLG
          ...children,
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