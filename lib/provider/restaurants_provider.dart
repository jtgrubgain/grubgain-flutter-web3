import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/bill_model.dart';
import 'package:app/models/common_model.dart';
import 'package:app/models/restaurant_list_model.dart';
import 'package:app/models/retaurant_detail_model.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/utils/app_constants.dart';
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

  Future<RestaurantListModel?> restaurantList(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;

    try {
      final response = await dio.get(AppConstants.restaurantList);

      if (response.data != null) {
        _restaurantListModel = RestaurantListModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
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

    try {
      final response = await dio.post(AppConstants.myBills, data: data);

      if (response.data != null) {
        _billModel = BillModel.fromJson({
          "status": 200,
          "message": "Bills Fetch",
          "list": [
            {
              "id": 3,
              "restaurant_id": 1,
              "customer_id": 1,
              "invoice_id": "1234",
              "txn_amount": "5000.000",
              "discount_percentage": 10,
              "discount_amount": "500.000",
              "tax_percent": 18,
              "tax_amount": "900.000",
              "tip_amount": "100.000",
              "total_amount": "5500.000",
              "created_at": "2025-06-24T14:12:48.000000Z",
              "status": "PAID",
              "restaurant": {
                "id": 1,
                "restaurant_id": "GBG000001",
                "restaurant_name": "Restaurant One",
                "address": "Madhuban Colony, Opp. Power House",
                "state": "Delhi",
                "district": null,
                "city": "Delhi NCR",
                "postal_code": null,
                "region": null,
                "country": 1,
                "currency": null,
                "email": "restaurant@gmail.com",
                "email_verified_at": null,
                "mobile": "9888989988",
                "mobile_verified_at": null,
                "referral_code": null,
                "referred_by_code": null,
                "membership_id": null,
                "restaurant_logo": null,
                "restaurant_user_name": "GBG000001",
                "password": "2y12bnxb/XDxMvlK86ZQzszKlujEXJ3y3.sgSIboYLPEYHrKNUJYJKlQW",
                "status": "approved",
                "comment": "testing",
                "iud_flag": null,
                "created_at": "2025-06-10T12:23:47.000000Z",
                "created_by": 1,
                "updated_at": "2025-06-24T13:37:01.000000Z",
                "updated_by": 1,
              },
            },
          ],
        });
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }

    return _billModel;
  }
}
