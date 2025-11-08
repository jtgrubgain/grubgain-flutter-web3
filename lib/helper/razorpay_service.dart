import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/helper/app_logger.dart';
import 'dart:convert';

class RazorpayService {
  static final RazorpayService _instance = RazorpayService._internal();
  factory RazorpayService() => _instance;
  RazorpayService._internal();

  Razorpay? _razorpay;
  Function(PaymentSuccessResponse)? onPaymentSuccess;
  Function(PaymentFailureResponse)? onPaymentError;
  Function(ExternalWalletResponse)? onExternalWallet;

  void initialize() {
    _razorpay = Razorpay();
    _razorpay?.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay?.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay?.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void dispose() {
    _razorpay?.clear();
    _razorpay = null;
  }

  void openPayment({
    required double amount,
    required String billNumber,
    String? orderId,
    String? restaurantName,
    String? contact,
    String? email,
  }) {
    if (_razorpay == null) {
      initialize();
    }

    var options = {
      'key': AppConstants.razorpayKeyId,
      'amount': (amount * 100).toInt(), // Amount in paise
      'name': restaurantName ?? 'Grubgain',
      'description': 'Bill Payment - $billNumber',
      'order_id': orderId, // Add order_id from create-order API response
      'prefill': {
        'contact': contact ?? '',
        'email': email ?? '',
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay?.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
      throw Exception('Error opening payment gateway: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Log full Razorpay response
    AppLogger.info('=== Razorpay Payment Success Response ===', tag: 'RAZORPAY');
    AppLogger.info('Payment ID: ${response.paymentId}', tag: 'RAZORPAY');
    AppLogger.info('Order ID: ${response.orderId}', tag: 'RAZORPAY');
    AppLogger.info('Signature: ${response.signature}', tag: 'RAZORPAY');
    
    // Log raw response data if available
    AppLogger.info('Response Type: ${response.runtimeType}', tag: 'RAZORPAY');
    AppLogger.info('Response toString: ${response.toString()}', tag: 'RAZORPAY');
    
    // Log the entire response object as JSON
    try {
      final responseMap = {
        'paymentId': response.paymentId,
        'orderId': response.orderId,
        'signature': response.signature,
      };
      AppLogger.info('Full Response JSON: ${jsonEncode(responseMap)}', tag: 'RAZORPAY');
      
      // Also log individual fields for debugging
      AppLogger.info('Payment ID (raw): ${response.paymentId}', tag: 'RAZORPAY');
      AppLogger.info('Order ID (raw): ${response.orderId}', tag: 'RAZORPAY');
      AppLogger.info('Signature (raw): ${response.signature}', tag: 'RAZORPAY');
    } catch (e) {
      AppLogger.error('Error logging response: $e', tag: 'RAZORPAY');
    }
    
    AppLogger.info('=== End Razorpay Response ===', tag: 'RAZORPAY');
    
    if (onPaymentSuccess != null) {
      onPaymentSuccess!(response);
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Log full Razorpay error response
    AppLogger.error('=== Razorpay Payment Error Response ===', tag: 'RAZORPAY');
    AppLogger.error('Error Code: ${response.code}', tag: 'RAZORPAY');
    AppLogger.error('Error Message: ${response.message}', tag: 'RAZORPAY');
    
    // Log the entire error response object
    try {
      final errorMap = {
        'code': response.code,
        'message': response.message,
      };
      AppLogger.error('Full Error Response: ${jsonEncode(errorMap)}', tag: 'RAZORPAY');
    } catch (e) {
      AppLogger.error('Error logging error response: $e', tag: 'RAZORPAY');
    }
    
    AppLogger.error('=== End Razorpay Error Response ===', tag: 'RAZORPAY');
    
    if (onPaymentError != null) {
      onPaymentError!(response);
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Log external wallet response
    AppLogger.info('=== Razorpay External Wallet Response ===', tag: 'RAZORPAY');
    AppLogger.info('Wallet Name: ${response.walletName}', tag: 'RAZORPAY');
    
    try {
      final walletMap = {
        'walletName': response.walletName,
      };
      AppLogger.info('Full Wallet Response: ${jsonEncode(walletMap)}', tag: 'RAZORPAY');
    } catch (e) {
      AppLogger.error('Error logging wallet response: $e', tag: 'RAZORPAY');
    }
    
    AppLogger.info('=== End Razorpay Wallet Response ===', tag: 'RAZORPAY');
    
    if (onExternalWallet != null) {
      onExternalWallet!(response);
    }
  }

  static void showPaymentDialog({
    required BuildContext context,
    required String title,
    required String message,
    required bool isSuccess,
    String? paymentId,
    String? orderId,
    String? signature,
    String? errorCode,
    String? errorMessage,
    String? walletName,
    VoidCallback? onOkPressed,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                isSuccess ? Icons.check_circle : Icons.error,
                color: isSuccess ? Colors.green : Colors.red,
                size: 28,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                if (paymentId != null) ...[
                  const SizedBox(height: 12),
                  _buildDetailRow('Payment ID', paymentId),
                ],
                if (orderId != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow('Order ID', orderId),
                ],
                if (signature != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow('Signature', signature),
                ],
                if (errorCode != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow('Error Code', errorCode),
                ],
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow('Error Message', errorMessage),
                ],
                if (walletName != null) ...[
                  const SizedBox(height: 8),
                  _buildDetailRow('Wallet', walletName),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                if (onOkPressed != null) {
                  onOkPressed();
                }
              },
              child: Text(
                'OK',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: ColorResources.appColorBlue,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            '$label:',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

