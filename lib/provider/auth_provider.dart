import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/common_model.dart';
import 'package:app/models/register_model.dart';
import 'package:app/models/verify_otp_model.dart';
import 'package:app/ui/screens/splash/splash.dart';
import 'package:app/utils/app_constants.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final DioClient dio;

  AuthProvider({required this.dio});

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CommonModel? _commonModel;
  CommonModel? get commonModel => _commonModel;

  Future<CommonModel?> sendOtp({required String email}) async {
    _isLoading = true;
    _errorMessage = null;
    _commonModel = null;
    notifyListeners();

    var data = {'email': email};

    try {
      final response = await dio.post(AppConstants.sendOTP, data: data);

      if (response.data != null) {
        _commonModel = CommonModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _commonModel;
  }

  VerifyOtpModel? _verifyOtpModel;

  Future<VerifyOtpModel?> verifyOTP({required String email, otp}) async {
    _isLoading = true;
    _errorMessage = null;
    _commonModel = null;
    notifyListeners();

    var data = {'email': email, "otp": otp};

    try {
      final response = await dio.post(AppConstants.verifyOTP, data: data);

      if (response.data != null) {
        _verifyOtpModel = VerifyOtpModel.fromJson(response.data);

        if (_verifyOtpModel?.token != null) {
          saveToken(_verifyOtpModel!.token!);
          saveCustomerId(_verifyOtpModel!.user!.id.toString());
        }
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _verifyOtpModel;
  }

  RegisterModel? _registerModel;
  RegisterModel? get registerModel => _registerModel;

  Future<RegisterModel?> registerCustomer(Map<String, dynamic> registerData) async {
    _isLoading = true;
    _errorMessage = null;
    _commonModel = null;
    notifyListeners();

    var data = {
      'customer_name': registerData["customer_name"],
      'email': registerData["email"],
      "mobile": registerData["mobile"],
      "address": registerData["address"],
      "city": registerData["city"],
      "state": registerData["state"],
      "country": registerData["country"],
    };

    try {
      final response = await dio.post(AppConstants.registerCustomer, data: data);

      if (response.data != null) {
        _registerModel = RegisterModel.fromJson(response.data);

        if (_registerModel?.token != null) {
          saveToken(_registerModel!.token!);
          saveCustomerId(_registerModel!.user!.id!.toString());
        }
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _registerModel;
  }

  Future<void> saveToken(String token) async {
    await dio.sharedPreferences.setString(AppConstants.authToken, token);
  }

  String? getToken() {
    return dio.sharedPreferences.getString(AppConstants.authToken);
  }

  Future<void> saveCustomerId(String token) async {
    await dio.sharedPreferences.setString(AppConstants.customerID, token);
  }

  String? getCustomerId() {
    return dio.sharedPreferences.getString(AppConstants.customerID);
  }

  Future<void> clearToken() async {
    await dio.sharedPreferences.remove(AppConstants.authToken);
  }

  Future<void> logOutCustomer(BuildContext context) async {
    dio.sharedPreferences.clear().then((cleared) {
      if (cleared) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => SplashScreen()));
      }
    });
  }

  VerifyOtpModel? _googleSignInModel;
  VerifyOtpModel? get googleSignInModel => _googleSignInModel;

  Future<VerifyOtpModel?> googleSignIn({
    required String email,
    required String customerName,
    required String googleId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _googleSignInModel = null;
    notifyListeners();

    var data = {
      'email': email,
      'customer_name': customerName,
      'google_id': googleId,
    };

    try {
      final response = await dio.post(AppConstants.googleSignIn, data: data);

      if (response.data != null) {
        _googleSignInModel = VerifyOtpModel.fromJson(response.data);

        if (_googleSignInModel?.token != null) {
          saveToken(_googleSignInModel!.token!);
          saveCustomerId(_googleSignInModel!.user!.id.toString());
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _googleSignInModel;
  }
}
