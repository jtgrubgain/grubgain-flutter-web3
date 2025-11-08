import 'package:app/helper/sized_box.dart';
import 'package:app/models/retaurant_detail_model.dart';
import 'package:app/ui/screens/order_calulation/components/dish_card_widget.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/razorpay_service.dart';
import 'package:app/ui/screens/paybill/paybill_screen.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class OrderSummaryPage extends StatefulWidget {
  final RestaurantInfo? restaurant;
  final List<MenuList> selectedDishes;

  const OrderSummaryPage({super.key, required this.restaurant, required this.selectedDishes});

  @override
  State<OrderSummaryPage> createState() => _OrderSummaryPageState();
}

class _OrderSummaryPageState extends State<OrderSummaryPage> {
  double taxRate = 0.05; // 5% GST - will be overridden by restaurant.gst
  double discount = 0;
  double tip = 0;
  final RazorpayService _razorpayService = RazorpayService();

  @override
  void initState() {
    super.initState();
    // Use GST from restaurant if available
    if (widget.restaurant?.gst != null) {
      taxRate = (widget.restaurant!.gst! / 100);
    }
    
    // Calculate discount from restaurant offer
    _calculateDiscount();
    
    // Initialize Razorpay Service
    _razorpayService.initialize();
    _razorpayService.onPaymentSuccess = _handlePaymentSuccess;
    _razorpayService.onPaymentError = _handlePaymentError;
    _razorpayService.onExternalWallet = _handleExternalWallet;
  }

  @override
  void dispose() {
    _razorpayService.dispose();
    super.dispose();
  }

  void _calculateDiscount() {
    if (widget.restaurant?.offer != null && widget.restaurant!.offer! > 0) {
      final offerValue = widget.restaurant!.offer!.toDouble();
      final discountType = widget.restaurant?.discountType?.toLowerCase() ?? 'percentage';
      
      if (discountType == 'percentage' || discountType == '%') {
        // Percentage discount
        discount = subTotal * (offerValue / 100);
      } else {
        // Fixed amount discount
        discount = offerValue;
      }
    } else {
      discount = 0;
    }
  }

  int get totalItems => widget.selectedDishes.fold(0, (sum, dish) => sum + dish.qty);

  int _getPriceAsInt(dynamic price) {
    if (price is int) return price;
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }

  int get subTotal => widget.selectedDishes.fold(0, (sum, dish) {
    final price = _getPriceAsInt(dish.price);
    return sum + price * dish.qty;
  });

  double get discountAmount {
    _calculateDiscount();
    return discount;
  }

  double get taxAmount => (subTotal - discountAmount) * taxRate;
  double get totalAmount => subTotal - discountAmount + taxAmount + tip;

  String _generateBillNumber() {
    // Generate a unique bill number (timestamp + random)
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(1000);
    return '${timestamp}${random}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.appBgColor,
      appBar: AppBar(
        title: Text("Order Summary", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: ColorResources.appColor,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RestaurantHeader(restaurantName: widget.restaurant?.restaurantName ?? ""),
              const SizedBox(height: 16),

              Expanded(child: DishList(dishes: widget.selectedDishes)),

              const SizedBox(height: 12),
              const Divider(thickness: 1.2, color: Colors.grey),

              TipSection(
                onTipAdded: (value) {
                  setState(() => tip = value);
                },
              ),

              const SizedBox(height: 12),

              SummarySection(
                subTotal: subTotal.toDouble(),
                taxAmount: taxAmount,
                totalItems: totalItems,
                discount: discountAmount,
                tip: tip,
                totalAmount: totalAmount,
                taxRate: taxRate * 100,
              ),

              15.heightBox,

              ElevatedButton(
                onPressed: () => _handlePayBill(),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  backgroundColor: ColorResources.appColorBlue,
                ),
                child: Text(
                  "Pay Now",
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handlePayBill() async {
    // Generate bill number
    final billNumber = _generateBillNumber();
    
    // Get customer ID from AuthProvider
    final customerId = Provider.of<AuthProvider>(context, listen: false).getCustomerId();
    
    if (customerId == null) {
      showErrorSnackBar(context, "Please login to continue", isError: true);
      return;
    }

    // Prepare menu items with correct calculations
    List<Map<String, dynamic>> menuItems = widget.selectedDishes.where((dish) => dish.qty > 0).map((item) {
      final price = _getPriceAsInt(item.price);
      final qty = item.qty;
      final totalPrice = price * qty;
      return {
        'menu_name': item.menuName ?? '',
        'price': price.toString(),
        'qty': qty.toString(),
        'total_price': totalPrice.toString(),
      };
    }).toList();

    // If no items selected, show error
    if (menuItems.isEmpty) {
      showErrorSnackBar(context, "Please select at least one item", isError: true);
      return;
    }

    // Calculate amounts
    final billAmount = subTotal.toDouble(); // Subtotal before tax
    final calculatedDiscount = discountAmount; // Discount from restaurant offer
    final calculatedTaxAmount = taxAmount; // Tax amount
    final calculatedPayableAmount = totalAmount; // Final amount after discount and tip

    // Prepare data map for payBill API
    Map<String, dynamic> data = {
      'rest_id': widget.restaurant?.id ?? 0,
      'bill_number': billNumber,
      'discount_amount': calculatedDiscount.toStringAsFixed(2),
      'billAmount': billAmount.toStringAsFixed(2),
      'gstAmount': calculatedTaxAmount.toStringAsFixed(2),
      'tipAmount': tip.toStringAsFixed(2),
      'payableAmount': calculatedPayableAmount.toStringAsFixed(2),
      'customerId': int.tryParse(customerId) ?? 0,
      'taxPercentage': (taxRate * 100).toStringAsFixed(2), // Convert to percentage
      'menuItems': menuItems,
    };

    CustomLoader.show(context);

    try {
      // Step 1: Pay bill via API
      final payBillResponse = await Provider.of<RestaurantsProvider>(context, listen: false).payBill(context, data);

      if (payBillResponse?.status != AppConstants.success200) {
        CustomLoader.hide(context);
        showErrorSnackBar(context, payBillResponse?.message ?? "Failed to pay bill", isError: true);
        return;
      }

      // Step 2: Create order via API and get order ID
      final orderId = await Provider.of<RestaurantsProvider>(context, listen: false).createOrderAndGetOrderId(
        context,
        customerId: int.tryParse(customerId) ?? 0,
        billNumber: billNumber,
        payableAmount: calculatedPayableAmount,
      );

      if (orderId == null || orderId.isEmpty) {
        CustomLoader.hide(context);
        showErrorSnackBar(context, "Failed to create order", isError: true);
        return;
      }

      // Step 3: Initiate Razorpay payment with order ID
      CustomLoader.hide(context);
      _openRazorpayPayment(calculatedPayableAmount, billNumber, orderId);
    } catch (e) {
      CustomLoader.hide(context);
      showErrorSnackBar(context, "Error initiating payment: $e", isError: true);
    }
  }

  void _openRazorpayPayment(double amount, String billNumber, String orderId) {
    try {
      _razorpayService.openPayment(
        amount: amount,
        billNumber: billNumber,
        orderId: orderId,
        restaurantName: widget.restaurant?.restaurantName,
        // You can get contact and email from user profile if needed
        // contact: userContact,
        // email: userEmail,
      );
    } catch (e) {
      showErrorSnackBar(context, "Error opening payment gateway: $e", isError: true);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Get customer ID from AuthProvider
    final customerIdStr = Provider.of<AuthProvider>(context, listen: false).getCustomerId();
    final customerId = int.tryParse(customerIdStr ?? '') ?? 0;
    // Pass payment ID as razorpay_order_id
    final razorpayOrderId = response.orderId ?? '';
    final razorpayPaymentId = response.paymentId ?? '';
    final razorpaySignature = response.signature ?? '';

    if (customerId == 0 || razorpayOrderId.isEmpty || razorpayPaymentId.isEmpty) {
      showErrorSnackBar(context, "Invalid payment information", isError: true);
      return;
    }

    // Call verify-payment API
    final verifyResponse = await Provider.of<RestaurantsProvider>(context, listen: false).verifyPayment(
      context,
      customerId: customerId,
      razorpayOrderId: razorpayOrderId,
      razorpayPaymentId: razorpayPaymentId,
      razorpaySignature: razorpaySignature,
    );

    // Show success dialog
    RazorpayService.showPaymentDialog(
      context: context,
      title: 'Payment Successful',
      message: verifyResponse?.status == AppConstants.success200
          ? (verifyResponse?.message ?? 'Payment verified successfully')
          : 'Payment ID: ${response.paymentId}\nOrder ID: ${response.orderId ?? "N/A"}\nSignature: ${response.signature ?? "N/A"}',
      isSuccess: true,
      paymentId: response.paymentId,
      orderId: response.orderId,
      signature: response.signature,
      onOkPressed: () {
        // Navigate to PayBillScreen after successful payment
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const PayBillScreen(isOnlyPaid: true)),
          (route) => false, // Remove all previous routes
        );
      },
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    // Show error dialog
    RazorpayService.showPaymentDialog(
      context: context,
      title: 'Payment Failed',
      message: 'Error Code: ${response.code}\nError Description: ${response.message}',
      isSuccess: false,
      errorCode: response.code.toString(),
      errorMessage: response.message ?? 'Unknown error',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    // Show external wallet dialog
    RazorpayService.showPaymentDialog(
      context: context,
      title: 'External Wallet Selected',
      message: 'Wallet: ${response.walletName}',
      isSuccess: false,
      walletName: response.walletName,
    );
  }
}

class RestaurantHeader extends StatelessWidget {
  final String restaurantName;

  const RestaurantHeader({super.key, required this.restaurantName});

  @override
  Widget build(BuildContext context) {
    return Text(
      restaurantName,
      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
    );
  }
}

class TipSection extends StatefulWidget {
  final Function(double) onTipAdded;

  const TipSection({super.key, required this.onTipAdded});

  @override
  State<TipSection> createState() => _TipSectionState();
}

class _TipSectionState extends State<TipSection> {
  final TextEditingController _tipCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: _buildInputField(
        label: "Add Tip (₹)",
        controller: _tipCtrl,
        onChanged: (value) {
          // Only allow integer values
          final val = int.tryParse(value) ?? 0;
          widget.onTipAdded(val.toDouble());
        },
      ),
    );
  }

  Widget _buildInputField({required String label, required TextEditingController controller, required Function(String) onChanged}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        // Only allow digits (integers only, no decimals)
        FilteringTextInputFormatter.digitsOnly,
      ],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
    );
  }
}

class SummarySection extends StatelessWidget {
  final double subTotal;
  final double taxAmount;
  final int totalItems;
  final double discount;
  final double tip;
  final double totalAmount;
  final double taxRate;

  const SummarySection({
    super.key,
    required this.subTotal,
    required this.taxAmount,
    required this.totalItems,
    required this.discount,
    required this.tip,
    required this.totalAmount,
    required this.taxRate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SummaryRow(label: "Subtotal", value: subTotal),
          if (discount > 0) SummaryRow(label: "Discount", value: -discount, color: Colors.green),
          SummaryRow(label: "GST (${taxRate.toStringAsFixed(0)}%)", value: taxAmount),
          SummaryRow(label: "Tip", value: tip, color: Colors.blue),
          SummaryRow(label: "Total Items", value: totalItems.toDouble(), isItemCount: true),
          const Divider(thickness: 1, color: Colors.grey, height: 20),
          SummaryRow(label: "Total Amount", value: totalAmount, isBold: true, color: Colors.deepOrange),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final bool isBold;
  final bool isItemCount;
  final Color? color;

  const SummaryRow({super.key, required this.label, required this.value, this.isBold = false, this.isItemCount = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
          Text(
            isItemCount ? "${value.toInt()}" : "₹${value.toStringAsFixed(2)}",
            style: GoogleFonts.poppins(fontSize: 14, fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, color: color),
          ),
        ],
      ),
    );
  }
}
