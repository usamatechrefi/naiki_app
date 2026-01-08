
class ApiEndpoints {
  // Auth
  static const String login = '/DonorRecipient/Login';
  static const String donorSignup = '/Donor/Signup';
  static const String recipientSignup = '/Recipient/Signup';
  static const String verifyOtp = '/Common/VerifyOTP';

  // Common
  static const String dropdown = '/common/dropdown';

  // Charity Requests
  static const String donationRequests = '/DonationRequests';
  static const String myDonations = '/DonationRequests/my-donations';
  static String assignToMe(String requestId) => '/DonationRequests/$requestId/AssignToMe';
  static String donateNow(String requestId) => '/DonationRequests/$requestId/donate-now';

  // Dashboard
  static const String dashboard = '/Dashboard';
  static const String donorDashboard = '/Dashboard/donor';
}
