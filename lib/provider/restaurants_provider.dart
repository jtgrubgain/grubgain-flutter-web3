import 'dart:io';

import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/bill_model.dart';
import 'package:app/models/common_model.dart';
import 'package:app/models/restaurant_list_model.dart';
import 'package:app/models/retaurant_detail_model.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/location_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RestaurantsProvider extends ChangeNotifier {
  RestaurantsProvider({required this.dio});
  bool _isLoading = false;
  String? _errorMessage;
  final DioClient dio;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CommonModel? _commonModel;
  CommonModel? get commonModel => _commonModel;

  RestaurantListModel? _restaurantListModel;
  RestaurantListModel? get restaurantListModel => _restaurantListModel;

  Future<RestaurantListModel?> restaurantList(BuildContext context, search) async {
    _isLoading = true;
    _errorMessage = null;

    final city = Provider.of<LocationServiceProvider>(context, listen: false).selectedLocation;
    // If "All" is selected, send empty string to API to get all restaurants
    final cityForApi = (city == "All" || city == null) ? "" : city;
    var data = {"city": cityForApi, "search": search ?? ""};
    
    print("RestaurantsProvider.restaurantList - Calling API with data: $data");

    try {
      final response = await dio.post(AppConstants.restaurantList, data: data);
      print("RestaurantsProvider.restaurantList - API Response received");

      if (response.data != null) {
        _restaurantListModel = RestaurantListModel.fromJson(response.data);
        print("RestaurantsProvider.restaurantList - Parsed ${_restaurantListModel?.lists?.length ?? 0} restaurants");
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print("RestaurantsProvider.restaurantList - Error: $e");
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _restaurantListModel;
  }

  RestaurantDetailModel? _restaurantDetailModel;
  RestaurantDetailModel? get restaurantDetailModel => _restaurantDetailModel;

  Future<RestaurantDetailModel?> restaurantDetail(BuildContext context, id) async {
    _isLoading = true;
    _errorMessage = null;
    _restaurantDetailModel = null;
    var data = {"restaurant_id": id};

    try {
      final response = await dio.post(AppConstants.restaurantDetails, data: data);

      if (response.data != null) {
        _restaurantDetailModel = RestaurantDetailModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _restaurantDetailModel;
  }

  BillModel? _billModel;
  BillModel? get billModel => _billModel;

  Future<BillModel?> getBillDetails(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;

    var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

    // try {
      final response = await dio.post(AppConstants.myBills, data: data);

      if (response.data != null) {
        _billModel = BillModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    // } catch (e) {
    //   _isLoading = false;
    //   _errorMessage = e.toString();
    //   notifyListeners();
    // }

    return _billModel;
  }

  Future<CommonModel?> createOrder(BuildContext context, {
    required int customerId,
    required String billNumber,
    required double payableAmount,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create data map for form-urlencoded
      Map<String, dynamic> formData = {
        'customer_id': customerId.toString(),
        'bill_number': billNumber,
        'payable_amount': payableAmount.toStringAsFixed(3),
      };

      print('Creating order with data: $formData');

      // Send POST request with application/x-www-form-urlencoded
      final response = await dio.post(
        AppConstants.createOrder,
        data: formData,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      // Parse response
      if (response.data != null) {
        _commonModel = CommonModel.fromJson(response.data);
        // Store the order ID in the message field temporarily if needed
        // The order field is in response.data['order']
        if (response.data is Map && response.data['order'] != null) {
          // We can access it via response.data['order'] in the calling code
        }
      }

      _isLoading = false;
      notifyListeners();
      return _commonModel;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Helper method to get order ID from create order response
  Future<String?> createOrderAndGetOrderId(BuildContext context, {
    required int customerId,
    required String billNumber,
    required double payableAmount,
  }) async {
    try {
      // Create data map for form-urlencoded
      Map<String, dynamic> formData = {
        'customer_id': customerId.toString(),
        'bill_number': billNumber,
        'payable_amount': payableAmount.toStringAsFixed(3),
      };

      print('Creating order with data: $formData');

      // Send POST request with application/x-www-form-urlencoded
      final response = await dio.post(
        AppConstants.createOrder,
        data: formData,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      // Extract order ID from response
      if (response.data != null && response.data is Map) {
        final orderId = response.data['order'] as String?;
        return orderId;
      }
      return null;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  Future<CommonModel?> verifyPayment(BuildContext context, {
    required int customerId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Create data map for form-urlencoded
      Map<String, dynamic> formData = {
        'customer_id': customerId.toString(),
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      };

      print('Verifying payment with data: $formData');

      // Send POST request with application/x-www-form-urlencoded
      final response = await dio.post(
        AppConstants.verifyPayment,
        data: formData,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      // Parse response
      if (response.data != null) {
        _commonModel = CommonModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
      return _commonModel;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

Future<CommonModel?> payBill(BuildContext context, Map<String, dynamic> data) async {
  _isLoading = true;
  _errorMessage = null;
  notifyListeners();

  try {
    final dynamic billImage = data["bill_image"];
    final bool hasBillImage = billImage != null;

    // ------------------------------------------
    // case 1 → MULTIPART (file upload)
    // ------------------------------------------
    if (hasBillImage) {
      MultipartFile billImageFile;

      // Determine file type safely
      if (billImage is String) {
        // String path
        billImageFile = await MultipartFile.fromFile(
          billImage,
          filename: billImage.split('/').last,
        );

      } else if (billImage is File) {
        billImageFile = await MultipartFile.fromFile(
          billImage.path,
          filename: billImage.path.split('/').last,
        );

      } else if (billImage is MultipartFile) {
        billImageFile = billImage;

      } else {
        throw Exception("Invalid bill_image type");
      }

      // Build FormData
      FormData formData = FormData.fromMap({
        "restaurant": data["rest_id"].toString(),
        "bill_number": data["bill_number"].toString(),
        "discount_amount": data["discount_amount"].toString(),
        "bill_amount": data["billAmount"].toString(),
        "gst_amount": data["gstAmount"].toString(),
        "tip_amount": data["tipAmount"].toString(),
        "payable_amount": data["payableAmount"].toString(),
        "customer_id": data["customerId"].toString(),
        "tax_percentage": data["taxPercentage"].toString(),
        "bill_type": data["bill_type"].toString(),
        "bill_image": billImageFile,
      });

      // Add menu items dynamically
      List<dynamic> menuItems = data["menuItems"] ?? [];
      for (int i = 0; i < menuItems.length; i++) {
        final item = menuItems[i];
        formData.fields.add(MapEntry('menu_name[$i]', item['menu_name'].toString()));
        formData.fields.add(MapEntry('price[$i]', item['price'].toString()));
        formData.fields.add(MapEntry('qty[$i]', item['qty'].toString()));
        formData.fields.add(MapEntry('total_price[$i]', item['total_price'].toString()));
      }

      print("Sending Multipart request...");
      print("Fields: ${formData.fields}");
      print("Uploading file: ${billImageFile.filename}");

      // Dio request
      final response = await dio.post(
        AppConstants.payBills,
        data: formData,
        options: Options(
          headers: {
            "Accept": "application/json",
            // DO NOT SET CONTENT-TYPE HERE → Dio will do it
          },
        ),
      );

      if (response.data != null) {
        _commonModel = CommonModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
      return _commonModel;
    }

    // ------------------------------------------
    // case 2 → NO FILE → x-www-form-urlencoded
    // ------------------------------------------
    Map<String, dynamic> formData = {
      "restaurant": data["rest_id"].toString(),
      "bill_number": data["bill_number"].toString(),
      "discount_amount": data["discount_amount"].toString(),
      "bill_amount": data["billAmount"].toString(),
      "gst_amount": data["gstAmount"].toString(),
      "tip_amount": data["tipAmount"].toString(),
      "payable_amount": data["payableAmount"].toString(),
      "customer_id": data["customerId"].toString(),
      "tax_percentage": data["taxPercentage"].toString(),
      "bill_type": data["bill_type"].toString(),
    };

    // Add menu items
    List<dynamic> menuItems = data["menuItems"] ?? [];
    for (int i = 0; i < menuItems.length; i++) {
      final item = menuItems[i];
      formData['menu_name[$i]'] = item['menu_name'].toString();
      formData['price[$i]'] = item['price'].toString();
      formData['qty[$i]'] = item['qty'].toString();
      formData['total_price[$i]'] = item['total_price'].toString();
    }

    print("Sending x-www-form-urlencoded request...");
    print(formData);

    final response = await dio.post(
      AppConstants.payBills,
      data: formData,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          "Accept": "application/json",
        },
      ),
    );

    if (response.data != null) {
      _commonModel = CommonModel.fromJson(response.data);
    }

    _isLoading = false;
    notifyListeners();
    return _commonModel;

  } catch (e) {
    _isLoading = false;
    _errorMessage = e.toString();
    notifyListeners();
    return null;
  }
}

}
