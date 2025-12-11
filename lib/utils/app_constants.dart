class AppConstants {
  static const String appName = "Grubgain";
  static const String appFontPopins = "Poppins";
  static const String googleApiKey = "AIzaSyCBKwJsMEmIcq5iKWzCDEheTZweLJIyMsM";
  // static const String googleApiKey = "AIzaSyCBKwJsMEmIcq5iKWzCDEheTZweLJIyMsM";
  static const List<String> googleMapAllowedCountries = ["in"];

  static const String baseUrl = "https://grubgain.com/api/";
  static const String sendOTP = "/send-otp";
  static const String verifyOTP = "/verify-otp";
  static const String registerCustomer = "/register";
  static const String googleSignIn = "/google-signin";
  static const String fetchProfile = "/fetch-profile";
  static const String updateProfile = "/update-profile";
  static const String restaurantList = "/restaurant-list";
  static const String restaurantDetails = "/restaurant-details";
  static const String myBills = "/my-bills";
  static const String payBills = "/pay-bill";
  static const String createOrder = "/create-order";
  static const String verifyPayment = "/verify-payment";
  static const String location = "/location";
  static const String getFeedback = "/get-feedback";
  static const String createFeedback = "/create-ticket";
  static const String getTicket = "/get-ticket";
  static const String submitFeedback = "/submit-feedback";
  static const String deleteUser = "/delete-user";

  static const int success200 = 200;

  //Pref
  static const String authToken = "auth_token";
  static const String customerID = "customer_id";

  //Razorpay
  // static const String razorpayKeyId = "rzp_test_RbwAWKye2OSvaS";
  // static const String razorpayKeySecret = "wb1b08lntZc21kfocsknCBac";
  static const String razorpayKeyId = "rzp_live_RknJ3wNi3Ud05a";
  static const String razorpayKeySecret = "tjrK1xj57CNORfaRAF06ERhc";
}
