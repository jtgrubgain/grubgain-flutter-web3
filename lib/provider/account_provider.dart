import 'package:app/datasource/remote/dio/dio_client.dart';
import 'package:app/models/common_model.dart' show CommonModel;
import 'package:app/models/profile_model.dart';
import 'package:app/models/feedback_list_model.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/models/ticket_list_model.dart';

class AccountProvider extends ChangeNotifier {
  final DioClient dio;

  AccountProvider({required this.dio});
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CommonModel? _commonModel;
  CommonModel? get commonModel => _commonModel;

  CustomerModel? _customerModel;
  CustomerModel? get customerModel => _customerModel;

  FeedbackListModel? _feedbackListModel;
  FeedbackListModel? get feedbackListModel => _feedbackListModel;

  TicketListModel? _ticketListModel;
  TicketListModel? get ticketListModel => _ticketListModel;

  Future<CustomerModel?> getFeedbackList(BuildContext context) async {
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

  Future<FeedbackListModel?> fetchFeedbackList(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

      final response = await dio.post(
        AppConstants.getFeedback,
        data: data,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      if (response.data != null) {
        _feedbackListModel = FeedbackListModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
      return _feedbackListModel;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<CommonModel?> submitFeedback({
    required BuildContext context,
    required String restaurantId,
    required String restaurant,
    required int rating,
    required String comment,
    required String orderId,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var data = {
        'restaurant_id': restaurantId,
        'restaurant': restaurant,
        'rating': rating.toString(),
        'comment': comment,
        'order_id': orderId,
        'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId(),
      };

      final response = await dio.post(
        AppConstants.submitFeedback,
        data: data,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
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

  Future<TicketListModel?> fetchTicketList(BuildContext context) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var data = {'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId()};

      final response = await dio.post(
        AppConstants.getTicket,
        data: data,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      if (response.data != null) {
        _ticketListModel = TicketListModel.fromJson(response.data);
      }

      _isLoading = false;
      notifyListeners();
      return _ticketListModel;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<CommonModel?> createTicket({
    required BuildContext context,
    required String subject,
    required String comment,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      var data = {
        'subject': subject,
        'comment': comment,
        'customer_id': Provider.of<AuthProvider>(context, listen: false).getCustomerId(),
      };

      final response = await dio.post(
        AppConstants.createFeedback, // Note: using createFeedback constant which is actually create-ticket
        data: data,
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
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
