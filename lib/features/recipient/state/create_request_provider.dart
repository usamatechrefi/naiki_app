import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/charity_request_model.dart';
import '../../../../data/models/dropdown/dropdown_response.dart';
import '../../../../data/services/charity_request_service.dart';
import 'dashboard_provider.dart';
import '../../common/state/request_types_provider.dart';
import '../../common/state/bank_types_provider.dart';

class CreateRequestState {
  final int currentStep;
  final String? requestType;
  final DropdownItem? selectedRequestType;
  final String description;
  final String amount;
  final String? bankName;
  final String accountHolderName;
  final String accountNumber;
  final String iban;
  final String? voiceMessagePath;
  final List<String> additionalPhotos;
  final Map<int, String> selectedDocuments;
  final bool isLoading;
  final String? error;
  final bool isStep1Valid;
  final bool isStep2Valid;
  final Map<int, String?> documentErrors;

  const CreateRequestState({
    this.currentStep = 0,
    this.requestType,
    this.selectedRequestType,
    this.description = '',
    this.amount = '',
    this.bankName,
    this.accountHolderName = '',
    this.accountNumber = '',
    this.iban = '',
    this.voiceMessagePath,
    this.additionalPhotos = const [],
    this.selectedDocuments = const {},
    this.isLoading = false,
    this.error,
    this.isStep1Valid = false,
    this.isStep2Valid = false,
    this.documentErrors = const {},
  });

  CreateRequestState copyWith({
    int? currentStep,
    String? requestType,
    DropdownItem? selectedRequestType,
    String? description,
    String? amount,
    String? bankName,
    String? accountHolderName,
    String? accountNumber,
    String? iban,
    String? voiceMessagePath,
    List<String>? additionalPhotos,
    Map<int, String>? selectedDocuments,
    bool? isLoading,
    String? error,
    bool? isStep1Valid,
    bool? isStep2Valid,
    Map<int, String?>? documentErrors,
    bool clearVoice = false,
    bool clearRequestType = false,
  }) {
    return CreateRequestState(
      currentStep: currentStep ?? this.currentStep,
      requestType: clearRequestType ? null : (requestType ?? this.requestType),
      selectedRequestType: clearRequestType ? null : (selectedRequestType ?? this.selectedRequestType),
      description: description ?? this.description,
      amount: amount ?? this.amount,
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      iban: iban ?? this.iban,
      voiceMessagePath: clearVoice ? null : (voiceMessagePath ?? this.voiceMessagePath),
      additionalPhotos: additionalPhotos ?? this.additionalPhotos,
      selectedDocuments: selectedDocuments ?? this.selectedDocuments,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isStep1Valid: isStep1Valid ?? this.isStep1Valid,
      isStep2Valid: isStep2Valid ?? this.isStep2Valid,
      documentErrors: documentErrors ?? this.documentErrors,
    );
  }
}

// ROLE: View Model / Business Logic
// RESPONSIBILITY: Manages the state of the request creation form, validation, and API interaction.
// SEPARATION: This generic logic is decoupled from the UI.
class CreateRequestNotifier extends StateNotifier<CreateRequestState> {
  final CharityRequestService _service;
  final Ref _ref;

  CreateRequestNotifier(this._service, this._ref) : super(const CreateRequestState());

  // LOOSE COUPLING: Dependencies (Service, Ref) are injected, making this class testable and independent of concrete implementations.


  void setRequestType(String? typeLabel) {
    if (typeLabel == null) {
      state = state.copyWith(clearRequestType: true, selectedDocuments: {});
    } else {
      final requestTypesState = _ref.read(requestTypesProvider);
      
      // Safety: find the item, or fallback to first if no items exist to avoid errors
      DropdownItem? selectedItem;
      try {
        selectedItem = requestTypesState.items.firstWhere(
          (item) => item.label == typeLabel
        );
      } catch (_) {
        selectedItem = requestTypesState.items.isNotEmpty ? requestTypesState.items.first : null;
      }

      state = state.copyWith(
        requestType: typeLabel,
        selectedRequestType: selectedItem,
        selectedDocuments: {}, // CRITICAL: Clear previously selected documents on type change
        documentErrors: {}, // Clear previous errors
      );
    }
    _validateStep1(showErrors: false);
  }

  void setDocument(int documentTypeId, String? path) {
    final updatedDocs = Map<int, String>.from(state.selectedDocuments);
    final updatedErrors = Map<int, String?>.from(state.documentErrors);
    
    if (path == null) {
      updatedDocs.remove(documentTypeId);
    } else {
      updatedDocs[documentTypeId] = path;
      updatedErrors.remove(documentTypeId); // Clear error when document is added
    }
    
    state = state.copyWith(
      selectedDocuments: updatedDocs,
      documentErrors: updatedErrors,
    );
    _validateStep1(showErrors: false);
  }

  void setDescription(String value) {
    state = state.copyWith(description: value);
    _validateStep1();
  }

  void setAmount(String value) {
    state = state.copyWith(amount: value);
    _validateStep2();
  }

  void setBankName(String? value) {
    state = state.copyWith(bankName: value);
    _validateStep2();
  }

  void setAccountNumber(String value) {
    state = state.copyWith(accountNumber: value);
    _validateStep2();
  }
  
  void setBankDetails({
    required String? bankName,
    required String accountHolderName,
    required String accountNumber,
    required String iban,
    required bool isValid,
  }) {
    state = state.copyWith(
      bankName: bankName,
      accountHolderName: accountHolderName,
      accountNumber: accountNumber,
      iban: iban,
      isStep2Valid: isValid && state.amount.trim().isNotEmpty,
    );
  }

  void setVoiceMessage(String? path) {
    if (path == null) {
      state = state.copyWith(clearVoice: true);
    } else {
      state = state.copyWith(voiceMessagePath: path);
    }
  }

  void addPhoto(String path) {
    state = state.copyWith(additionalPhotos: [...state.additionalPhotos, path]);
  }

  void removePhoto(int index) {
    if (index >= 0 && index < state.additionalPhotos.length) {
      final updatedPhotos = List<String>.from(state.additionalPhotos)..removeAt(index);
      state = state.copyWith(additionalPhotos: updatedPhotos);
    }
  }

  void setPhotos(List<String> paths) {
    state = state.copyWith(additionalPhotos: paths);
  }

  void nextStep() {
    if (state.currentStep == 0) {
      if (_validateStep1(showErrors: true)) {
        state = state.copyWith(currentStep: 1, error: null);
      } else {
        state = state.copyWith(error: 'Please fill all required fields correctly.');
      }
    }
  }

  void previousStep() {
    if (state.currentStep > 0) {
      state = state.copyWith(currentStep: state.currentStep - 1, error: null);
    }
  }

  bool _validateStep1({bool showErrors = false}) {
    final hasRequestType = state.requestType != null;
    final hasDescription = state.description.trim().isNotEmpty;
    
    // Check if all children (document types) have been uploaded
    bool hasAllDocuments = true;
    final Map<int, String?> newErrors = Map<int, String?>.from(state.documentErrors);

    if (state.selectedRequestType?.children != null && state.selectedRequestType!.children!.isNotEmpty) {
      for (final docType in state.selectedRequestType!.children!) {
        final isUploaded = state.selectedDocuments.containsKey(docType.id) && state.selectedDocuments[docType.id]!.isNotEmpty;
        if (!isUploaded) {
          hasAllDocuments = false;
          if (showErrors) {
            newErrors[docType.id] = 'Please upload ${docType.label}';
          }
        } else {
          newErrors.remove(docType.id);
        }
      }
    }

    final isValid = hasRequestType && hasDescription && hasAllDocuments;
    state = state.copyWith(
      isStep1Valid: isValid,
      documentErrors: showErrors ? newErrors : state.documentErrors,
    );
    return isValid;
  }

  bool _validateStep2() {
    final isValid = state.bankName != null &&
        state.accountNumber.trim().isNotEmpty &&
        state.amount.trim().isNotEmpty;
    state = state.copyWith(isStep2Valid: isValid);
    return isValid;
  }

  // ACTION: Submit the request
  // LOGIC: Validates final step, calls API service, and updates state.
  Future<bool> submitRequest() async {
    if (!_validateStep2()) {
      state = state.copyWith(error: 'Please fill all required fields.');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final requestTypeId = state.selectedRequestType?.id ?? 1;
      final bankTypeId = _getBankTypeId(state.bankName);
      final amount = int.tryParse(state.amount) ?? 0;

      // Map structured documents to CreateCharityRequest. 
      // Note: We'll need to update CharityRequestService to use these.
      // For now, we'll pass them in a way that the service can handle.
      
      final request = CreateCharityRequest(
        requestTypeId: requestTypeId,
        story: state.description,
        targetAmount: amount,
        cityId: 1,
        voice: state.voiceMessagePath,
        // We'll pass the documents as a list of "id|path" or update the model.
        // Given minimal changes, let's see how CharityRequestService handles documents.
        documents: state.selectedDocuments.entries.map((e) => "${e.key}|${e.value}").toList(),
        bankTypeId: bankTypeId,
        accountNumber: state.accountNumber,
        accountTitle: state.accountHolderName.isNotEmpty ? state.accountHolderName : 'Unknown User',
      );

      await _service.createDonationRequest(request);
      
      // Refresh Dashboard
      _ref.read(dashboardProvider.notifier).fetchDashboard();
      
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  int _getBankTypeId(String? name) {
    if (name == null) return 1;
    
    final bankTypesState = _ref.read(bankTypesProvider);
    final matchedItem = bankTypesState.items.firstWhere(
      (item) => item.label == name,
      orElse: () => bankTypesState.items.isNotEmpty ? bankTypesState.items.first : const DropdownItem(id: 1, label: ''),
    );
    
    return matchedItem.id;
  }

  void reset() {
    state = const CreateRequestState();
  }
}

// LOOSE COUPLING: Provider abstracts the Notifier creation. UI only depends on this provider, not the Notifier class directly.
final createRequestProvider = StateNotifierProvider.autoDispose<CreateRequestNotifier, CreateRequestState>((ref) {
  // DEPENDENCY INJECTION: Service is resolved via Riverpod, allowing for easy swapping (e.g., for mocks).
  final service = ref.read(charityRequestServiceProvider);
  return CreateRequestNotifier(service, ref);
});
