# Naiki App - Technical API Documentation

This document provides a comprehensive overview of the API integrations within the Naiki App, detailing the data flow, architecture, and implementation specifics for developers and reviewers.

---

## 1. Project Architecture Overview

The Naiki App follows a **Layered Clean Architecture** pattern combined with **Riverpod** for state management:

1.  **UI Layer**: Flutter Widgets (Screens & Components).
2.  **State Layer (Notifier)**: Manages UI state, handles user interactions, and communicates with Services.
3.  **Service Layer**: Handles HTTP requests, file uploads, and raw data processing.
4.  **Model Layer**: Type-safe Data Transfer Objects (DTOs) for requests and responses.

---

## 2. Authentication & Signup

### 2.1 Recipient Signup API
**Purpose**: Registers a new recipient user with personal details, marital status, and CNIC documentation.

*   **Endpoint**: `/Recipient/Signup`
*   **Method**: `POST`
*   **Request Model**: `RecipientSignupRequest`
*   **Flow**: UI captures data -> `AuthNotifier` formats and calls -> `RecipientSignupService` -> Backend.
*   **Key Fields**: `fullName`, `cnic`, `phone`, `email`, `dateOfBirth`, `maritalStatusId`, `cnicFrontUrl`, `cnicBackUrl`.
*   **Files Involved**:
    *   `lib/data/models/recipient_signup_model.dart`
    *   `lib/data/services/recipient_signup_service.dart`
    *   `lib/features/auth/ui/registration/recipient_signup_screen.dart`

### 2.2 Donor Signup API
**Purpose**: Registers a new donor user.

*   **Endpoint**: `/Donor/Signup`
*   **Method**: `POST`
*   **Request Model**: `DonorSignupRequest`
*   **Key Fields**: `fullName`, `cnic`, `phone`, `email`, `sourceOfIncomeId`.
*   **Files Involved**:
    *   `lib/data/models/donar_signup_model.dart`
    *   `lib/data/services/donar_signup_service.dart`

### 2.3 Login & OTP Verification
**Purpose**: Authenticates users using CNIC and verifies them via OTP.

*   **Login Endpoint**: `/DonorRecipient/Login` (Method: `POST`)
*   **Verification Endpoint**: `/Common/VerifyOTP` (Method: `POST`)
*   **Storage**: On success, `token` and `userRole` are saved in `TokenStorage` (Secure Storage) and `AppStorage`.
*   **Files Involved**:
    *   `lib/data/services/donar_recipient_login_service.dart`
    *   `lib/data/services/otp_service.dart`
    *   `lib/core/platform/secure_storage.dart`

---

## 3. Charity Request Management

### 3.1 Request Creation API (Multipart)
**Purpose**: Allows recipients to create a donation request with text description, banking data, and media attachments.

*   **Endpoint**: `/DonationRequests`
*   **Method**: `POST` (Multipart/Form-Data)
*   **Media Handling**: This API uses a unified `Documents[]` array for all file uploads.
*   **Special Mapping**:
    *   **Images**: Sent as `Documents[i].File` with `DocumentTypeId: 1`.
    *   **Voice**: Sent as `Documents[i].File` with `DocumentTypeId: 2`.
*   **Request Model**: `CreateCharityRequest`
*   **Implementation Logic**:
    ```dart
    // Uses indexing to map multiple files to the backend array
    multipartRequest.fields['Documents[$index].DocumentTypeId'] = "1";
    multipartRequest.files.add(http.MultipartFile.fromPath('Documents[$index].File', path));
    ```
*   **Files Involved**:
    *   `lib/data/services/charity_request_service.dart` (Multipart logic)
    *   `lib/features/recipient/state/create_request_provider.dart` (Form state management)
    *   `lib/shared/widgets/media/voice_recorder.dart` (Voice recording UI)

---

## 4. Common & Search Services (Dropdowns)

All dropdown APIs share a common service pattern using the `DropdownService`.

### 4.1 Marital Status API
*   **Endpoint**: `/common/dropdown`
*   **Request Body**: `{"dropdownType": "MaritalStatus"}`
*   **UI Integration**: Integrated into `RecipientSignupScreen` using `CustomDropdownField`.
*   **Mapping**: UI displays labels (e.g., "Single"), but submits the corresponding `id` (e.g., `1`) to the signup API.

### 4.2 Bank Selection API
*   **Endpoint**: `/common/dropdown`
*   **Request Body**: `{"dropdownType": "Bank"}`
*   **Usage**: Used in Step 2 of Request Creation to select the target bank.

### 4.3 Request Type API
*   **Endpoint**: `/common/dropdown`
*   **Request Body**: `{"dropdownType": "RequestType"}`
*   **Usage**: Used in Step 1 of Request Creation (e.g., Food, Medicine, Education).

---

## 5. Reusable UI Components

The Naiki app emphasizes UI consistency and DRY (Don't Repeat Yourself) principles:

*   **`CustomDropdownField`**: Standardized dropdown with support for dynamic API responses, theme-consistent borders, and validation logic.
*   **`TextInputField` & `CustomTextField`**: Shared styling for all text inputs, managing padding, radius, and border colors uniformly.
*   **`VoiceRecorderComponent`**: Highly interactive component for recording, playing back, and deleting audio messages. It handles permission checking and local state cleanup internally.
*   **`ImagePickerComponent`**: Handles both single and multiple photo selections from gallery or camera.

---

## 6. Error Handling & Validation

*   **Client-Side**: Every form utilizes `GlobalKey<FormState>` and a dedicated `Validators` utility class for real-time feedback (e.g., CNIC format, empty checks, word counts).
*   **Service-Side**:
    *   Checks for file existence before upload.
    *   Handles `401 Unauthorized` by alerting the UI to redirect to login.
    *   Provides user-friendly translations for server error messages via `AppExceptions`.
*   **Connectivity**: Integrated checks within `HttpClient` to catch network timeouts or offline scenarios before the request is even sent.

---

## 7. Data Flow: UI to API

1.  **User Input**: User enters data into `CustomTextField` or `ImagePicker`.
2.  **Local State**: `Notifier` (e.g., `AuthNotifier`) stores the input.
3.  **Submission**: User clicks "Submit". UI calls `notifier.submit()`.
4.  **Transformation**: Notifier converts the local state into a Request Model (DTO).
5.  **API Call**: Service receives the model, attaches the `Bearer Token` from secure storage, and executes the HTTP request.
6.  **Response Handling**: Service parses the JSON response into a Response Model and returns it to the Notifier.
7.  **Final Update**: Notifier updates the UI (e.g., shows success dialog/reset form) based on the result.
