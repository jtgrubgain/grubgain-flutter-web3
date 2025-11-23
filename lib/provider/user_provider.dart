import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/common_model.dart' show CommonModel;
import 'package:app/models/profile_model.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UserProvider extends ChangeNotifier {
  final DioClient dio;

  UserProvider({required this.dio});
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CommonModel? _commonModel;
  CommonModel? get commonModel => _commonModel;

  CustomerModel? _customerModel;
  CustomerModel? get customerModel => _customerModel;

  Future<CustomerModel?> customerProfile(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;

    var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

    try {
      final response = await dio.post(AppConstants.fetchProfile, data: data);

      if (response.data != null) {
        _customerModel = CustomerModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _customerModel;
  }

  Future<CommonModel?> updateCustomerProfile(BuildContext context, Map<String, String?> userData) async {
    _isLoading = true;
    _errorMessage = null;
    _commonModel = null;
    notifyListeners();

    var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

    data.addAll(userData);

    try {
      final response = await dio.post(AppConstants.updateProfile, data: data);

      if (response.data != null) {
        _commonModel = CommonModel.fromJson(response.data);

        if (_commonModel?.status == AppConstants.success200) {
          customerProfile(context);
        }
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

  Future<CommonModel?> deleteUser(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    _commonModel = null;
    notifyListeners();

    var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

    try {
      final response = await dio.post(AppConstants.deleteUser, data: data);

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
}
