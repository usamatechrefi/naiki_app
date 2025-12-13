# Naiki App - Project Documentation

## 1. Project Introduction

### What is the Naiki app?
Naiki is a mobile application built with Flutter designed to bridge the gap between donors (Mutasaddiq) and recipients (Mustahiq). It facilitates transparent and direct charity by allowing recipients to create specific requests for help and donors to browse and fulfill these requests.

### Why it was created?
The app was created to solve the problem of lack of trust and transparency in charitable giving. Often donors do not know if their money reaches the deserving people. Naiki aims to provide a platform where donors can see verified requests and donate directly or through the platform, ensuring their contribution makes a real impact.

### Who are the users?
- **Recipients (Mustahiq)**: Individuals seeking financial assistance for various needs (medical, education, food, etc.).
- **Donors (Mutasaddiq)**: Individuals willing to help by donating money to fulfill requests.
- **Admin**: Oversees the platform, verifies users and requests (implied role for management).

### Key Objectives
- **Transparency**: Clear visibility of requests and where donations go.
- **Dignity**: allowing recipients to request help in a dignified manner.
- **Ease of Use**: Simple flows for both creating requests and making donations.
- **Trust**: Verification processes to ensure authenticity of requests.

---

## 2. Technology Stack

### Core Technologies
- **Flutter**: Selected as the cross-platform framework to build a single codebase for both Android and iOS, ensuring consistent UI/UX and faster development.
- **Dart**: The programming language used for Flutter, known for its optimization for UI and fast performance.

### State Management
- **Riverpod**: Used for state management.
    - **Why Selected**: Riverpod is a compile-safe, testable, and robust state management solution. It overcomes the limitations of the original Provider package by not depending on the widget tree, making it safer and more scalable.
    - **Benefits**: It improves readability, allows for easy dependency injection, and ensures that the app's state is predictable and easy to debug.

### Other Tools & Libraries
- **flutter_secure_storage**: For securely storing sensitive data like authentication tokens.
- **json_annotation / json_serializable**: For generating code to handle JSON serialization/deserialization efficiently.
- **http**: For making network requests to backend APIs.
- **intl**: For date formatting and internationalization support.
- **shared_preferences**: For storing simple key-value pairs (e.g., onboarding status).
- **image_picker**: For selecting images from the gallery or camera (used in profile and request creation).
- **record / audioplayers**: For recording and playing voice messages in requests.
- **permission_handler**: To handle runtime permissions for camera, microphone, etc.

---

## 3. App Architecture

The project follows a **Feature-Based Architecture** combined with **Clean Architecture** principles. This ensures that code related to a specific feature is grouped together, making it easy to navigate and maintain.

### Folder Structure
```
lib/
├── core/               # Core utilities, constants, and configuration
│   ├── config/         # Routes, themes, environment config
│   ├── constants/      # App colors, text styles, API endpoints
│   ├── utils/          # Helper functions (validators, formatters)
│   └── network/        # Network clients and error handling
├── data/               # Data layer
│   ├── models/         # Data models (PODOs)
│   ├── repositories/   # Repositories handling data fetching
│   └── services/       # API services
├── features/           # Feature-specific code
│   ├── auth/           # Authentication (Login, Signup, Onboarding)
│   ├── donor/          # Donor-specific screens and logic
│   ├── recipient/      # Recipient-specific screens and logic
│   └── shared_screens/ # Screens used by multiple features (Splash)
├── shared/             # Reusable widgets and components
└── main.dart           # Entry point
```

### Data Flow
The app follows a unidirectional data flow:
1.  **UI**: The widget layer triggers an event (e.g., user taps a button).
2.  **Provider/Notifier**: The event is handled by a Riverpod provider (e.g., `CreateRequestNotifier`).
3.  **State Update**: The notifier processes the logic and updates the immutable `State`.
4.  **UI Rebuild**: The UI listens to the state changes and rebuilds automatically to reflect the new state.

**Flow Diagram:**
`UI (View) -> Provider (ViewModel/Controller) -> Repository (Data) -> API/Local DB`
`UI (View) <- State Change Notification <- Provider`

---

## 4. State Management (Riverpod) Explanation

### How Riverpod is used
Riverpod is used to manage global and local state across the application. We primarily use `StateNotifierProvider` to manage complex state logic and `Provider` for dependency injection.

### Key Providers Used
- **StateNotifierProvider**: Used for features with complex logic and state updates, such as `createRequestProvider`. It exposes a `StateNotifier` that manages an immutable state object.
- **Provider**: Used for simple values or dependencies that don't change often.
- **FutureProvider**: (Likely used) For asynchronous operations like fetching initial data.

### Example: Create Request Flow
In `CreateRequestNotifier`, the state is an immutable class `CreateRequestState` holding fields like `description`, `amount`, `isLoading`, etc.
- **Reading State**: Screens use `ref.watch(createRequestProvider)` to rebuild when state changes.
- **Updating State**: Screens use `ref.read(createRequestProvider.notifier).setAmount(value)` to trigger updates.

### Why this is scalable
- **Decoupling**: UI logic is separated from business logic.
- **Testability**: Notifiers can be unit tested easily without UI.
- **Maintainability**: State is immutable and changes are explicit, reducing bugs.

---

## 5. Screens Overview

### Common Screens
- **Splash Screen**: Initial loading screen checking auth state.
- **Onboarding Screens**: Introduces the app features to new users.
- **Welcome Screen**: Entry point to choose between Login or Signup.

### Authentication
- **Sign In Screen**: User login.
- **Registration Phone Screen**: Step 1 of signup (Phone number).
- **OTP Verification Screen**: Verifies the phone number.
- **Donor/Recipient Signup Screen**: Detailed profile creation forms.

### Recipient Features
- **Dashboard**: Overview of requests and status.
- **Profile Creation**: Multi-step flow (Personal Info, Contact Info, Story).
- **Create Request**: Flow to create a new charity request (Description, Amount, Bank Info, Media).
- **Verification**: Upload screens for CNIC and other documents.

### Donor Features
- **Dashboard**: Overview of donations and suggested requests.
- **Browse Women**: List of verified women recipients to support.
- **Donation Amount**: Screen to select or enter donation amount.
- **Payment**: Payment processing screen.

---

## 6. Features & Functionality

### User Authentication
- Secure login and signup flows.
- Role-based access (Donor vs Recipient).
- OTP verification for security.

### Profile Creation
- Detailed profiles for recipients to build trust.
- Image upload for profile pictures.
- Story writing section for recipients to explain their situation.

### Request Creation System
- **Multi-step Form**: Guides recipients through creating a request.
- **Financial Info**: Input for Bank Name, Account Number, IBAN.
- **Media Support**: Ability to upload photos and record voice messages to explain needs.
- **Validation**: strict validation to ensure complete information.

### Donation Workflow
- **Browse**: Donors can browse requests with filters.
- **Donate**: Seamless flow to select amount and pay.
- **Transparency**: Donors can see the impact of their donation.

### Reusable Components
- **AppColors & TextStyles**: Centralized theme configuration in `lib/core/constants`.
- **Custom Widgets**: Reusable buttons, text fields, and cards in `lib/shared/widgets`.

---

## 7. Models Used

The application uses strong typing with Dart models to ensure data integrity.

- **UserModel**: Base user information.
- **RecipientModel**: Extended user model with recipient-specific fields (story, verification status).
- **DonorModel**: Extended user model for donors.
- **CharityRequestModel**: Represents a request for help (title, description, amount, status).
- **DonationModel**: Records a donation transaction.
- **DocumentModel**: Represents uploaded documents (CNIC, etc.).
- **PaymentModel**: Handles payment transaction details.
- **VerificationModel**: Tracks the verification status of a user.

**Purpose**: These models map JSON data from APIs to Dart objects, ensuring that the app works with structured data rather than raw maps.

---

## 8. Navigation Flow

Navigation is managed via `AppRoutes` in `lib/core/config/app_routes.dart`.

**General Flow:**
1.  **Splash** -> **Onboarding** (if first time) -> **Welcome**
2.  **Welcome** -> **Sign In** OR **Registration**

**Recipient Flow:**
1.  **Login** -> **Recipient Dashboard**
2.  **Dashboard** -> **Create Request**
3.  **Dashboard** -> **Profile**

**Donor Flow:**
1.  **Login** -> **Donor Dashboard**
2.  **Dashboard** -> **Browse Women** -> **Donation Amount** -> **Payment**

---

## 9. Scalability, Maintainability & Reusability

### Scalability
- The **Feature-First** folder structure allows the app to grow without becoming cluttered. New features can be added as new folders without affecting existing code.
- **Riverpod** handles state efficiently, ensuring performance doesn't degrade as the app grows.

### Maintainability
- **Clean Architecture** separates concerns. Changing the UI doesn't break business logic, and changing data sources doesn't break the UI.
- **Constants**: Colors, styles, and strings are centralized, making global updates easy.

### Reusability
- **Shared Widgets**: Common UI elements (Buttons, Input Fields, Cards) are in `lib/shared`, reducing code duplication.
- **Utils**: Helper functions are shared across the app.

---

## 10. Conclusion

The **Naiki** application is a robust, well-architected Flutter solution designed to bring transparency and ease to charitable giving. By leveraging **Flutter** and **Riverpod**, it ensures a high-quality user experience, maintainable code, and a scalable foundation for future growth.

### Future Upgrades
- **Real-time Chat**: Between donors and recipients (if appropriate).
- **Payment Gateway Integration**: Stripe / JazzCash / EasyPaisa.
- **Admin Panel**: Web-based admin panel for verification management.
- **Push Notifications**: For updates on request status and donations.

---
*Generated for Naiki Project Documentation*
