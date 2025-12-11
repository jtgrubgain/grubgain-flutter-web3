import 'package:app/helper/show_toast.dart';
import 'package:app/helper/razorpay_service.dart';
import 'package:app/models/bill_model.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/ui/screens/feedback/create_feedback_screen.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class BillDetailScreen extends StatefulWidget {
  final ListElement bill;
  const BillDetailScreen({super.key, required this.bill});

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  bool _isLoading = false;
  ListElement? _currentBill;
  final RazorpayService _razorpayService = RazorpayService();

  @override
  void initState() {
    super.initState();
    _currentBill = widget.bill;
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

  // Get amounts from API response
  ListElement get bill => _currentBill ?? widget.bill;
  double get txnAmount => double.tryParse(bill.txnAmount ?? "0") ?? 0;
  double get discountAmount => double.tryParse(bill.discountAmount ?? "0") ?? 0;
  double get taxAmount => double.tryParse(bill.taxAmount ?? "0") ?? 0;
  double get tipAmount => double.tryParse(bill.tipAmount ?? "0") ?? 0;
  double get totalAmount => double.tryParse(bill.totalAmount ?? "0") ?? 0;
  int get taxPercent => bill.taxPercent ?? 0;
  bool get canGiveFeedback => (bill.feedback ?? 1) == 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        
        title: Text(
          "Order Details",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: ColorResources.appColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant Header Section
              _buildRestaurantHeader(bill),
              
              const SizedBox(height: 20),
              
              // Bill Info Section
              _buildBillInfoSection(bill),
              
              const SizedBox(height: 20),
              
              // Menu Items Section
              if (bill.menuList != null && bill.menuList!.isNotEmpty)
                _buildMenuItemsSection(bill),
              
              const SizedBox(height: 20),
              
              // Amount Breakdown Section
              _buildAmountBreakdownSection(),
              
              const SizedBox(height: 20),
              
              // Action Buttons
              _buildActionButtons(),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantHeader(ListElement bill) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (bill.restaurant?.restaurantLogo != null)
            Container(
              height: 120,
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: NetworkImage(bill.restaurant!.restaurantLogo.toString()),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          Text(
            bill.restaurant?.restaurantName ?? "Restaurant",
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      bill.restaurant?.address ?? "Location not available",
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillInfoSection(ListElement bill) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            "Bill ID",
            bill.invoiceId ?? 'N/A',
            isBold: true,
          ),
          const Divider(height: 24),
          _buildInfoRow(
            "Order Date",
            bill.createdAt != null
                ? DateFormat('dd MMM yyyy, hh:mm a').format(bill.createdAt!)
                : 'N/A',
          ),
          // const Divider(height: 24),
          // _buildInfoRow(
          //   "Order Status",
          //   bill.status ?? 'N/A',
          //   statusColor: _getOrderStatusColor(bill.status),
          // ),
          const Divider(height: 24),
          _buildInfoRow(
            "Payment Status",
            _getPaymentStatusText(bill.paymentStatus),
            statusColor: _getPaymentStatusColor(bill.paymentStatus),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false, Color? statusColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade700,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: statusColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  Color _getOrderStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getPaymentStatusText(String? paymentStatus) {
    if (paymentStatus == null) {
      return 'Payment details not available';
    }
    
    final status = int.tryParse(paymentStatus);
    switch (status) {
      case 1:
        return 'Complete';
      case 0:
        return 'Pending';
      case 3:
        return 'Failed';
      default:
        return 'Payment details not available';
    }
  }

  Color _getPaymentStatusColor(String? paymentStatus) {
    if (paymentStatus == null) {
      return Colors.grey;
    }
    
    final status = int.tryParse(paymentStatus);
    switch (status) {
      case 1:
        return Colors.green;
      case 0:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildMenuItemsSection(ListElement bill) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Order Items",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          ...bill.menuList!.map((item) => _buildMenuItemRow(item)),
        ],
      ),
    );
  }

  Widget _buildMenuItemRow(MenuList item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.menuName ?? 'Item',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Qty: ${item.qty ?? 0} × ₹${item.price ?? 0}",
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            "₹${(item.totalPrice ?? 0).toStringAsFixed(2)}",
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountBreakdownSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Amount Breakdown",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildAmountRow("Subtotal", txnAmount),
          if (discountAmount > 0) ...[
            const SizedBox(height: 8),
            _buildAmountRow("Discount", -discountAmount, color: Colors.green),
          ],
          if (taxAmount > 0) ...[
            const SizedBox(height: 8),
            _buildAmountRow("GST (${taxPercent}%)", taxAmount),
          ],
          if (tipAmount > 0) ...[
            const SizedBox(height: 8),
            _buildAmountRow("Tip", tipAmount),
          ],
          const Divider(height: 24, thickness: 1),
          const SizedBox(height: 8),
          _buildAmountRow("Grand Total", totalAmount, isBold: true),
        ],
      ),
    );
  }

  Widget _buildAmountRow(String label, double amount, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: color ?? Colors.black87,
          ),
        ),
        Text(
          amount >= 0 ? "₹${amount.toStringAsFixed(2)}" : "-₹${amount.abs().toStringAsFixed(2)}",
          style: GoogleFonts.poppins(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
            color: color ?? (isBold ? ColorResources.appColorOrage : Colors.black87),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    // Check paymentStatus: 1 = Complete, 0 = Pending, 3 = Failed, null = Not available
    final paymentStatus = int.tryParse(bill.paymentStatus ?? '');
    final isPaid = paymentStatus == 1;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          if (!isPaid)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorResources.appColorBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _handlePayBill,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        "Pay Now",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          if (isPaid && canGiveFeedback) ...[
            if (!isPaid) const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: ColorResources.appColorOrage, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: _handleGiveFeedback,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star, color: ColorResources.appColorOrage, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      "Give Feedback",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: ColorResources.appColorOrage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (isPaid && !canGiveFeedback) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green.shade700, size: 24),
                  const SizedBox(width: 8),
                  Text(
                    "Order Completed",
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _handlePayBill() async {
    setState(() => _isLoading = true);

    try {
      // Step 1: Create order via API and get order ID
      final customerId = bill.customerId ?? 0;
      final billNumber = bill.invoiceId ?? '';
      
      if (customerId == 0 || billNumber.isEmpty) {
        setState(() => _isLoading = false);
        showErrorSnackBar(context, "Invalid bill information", isError: true);
        return;
      }

      // Create order and get order ID from response
      final orderId = await Provider.of<RestaurantsProvider>(context, listen: false).createOrderAndGetOrderId(
        context,
        customerId: customerId,
        billNumber: billNumber,
        payableAmount: totalAmount,
      );

      if (orderId == null || orderId.isEmpty) {
        setState(() => _isLoading = false);
        showErrorSnackBar(context, "Failed to create order", isError: true);
        return;
      }

      // Step 2: Initiate Razorpay payment with order ID
      _razorpayService.openPayment(
        amount: totalAmount,
        billNumber: billNumber,
        orderId: orderId,
        restaurantName: bill.restaurant?.restaurantName,
        
      );

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      showErrorSnackBar(context, "Error initiating payment: $e", isError: true);
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    // Verify payment with backend
    final customerId = bill.customerId ?? 0;
    // Pass payment ID as razorpay_order_id
    final razorpayOrderId = response.paymentId ?? '';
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
        // Refresh the bill details and navigate back
        Provider.of<RestaurantsProvider>(context, listen: false).getBillDetails(context).then((_) {
          Navigator.pop(context);
        });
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

  void _handleGiveFeedback() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateFeedbackScreen(
          orderId: bill.invoiceId ?? '',
          restaurantId: bill.restaurantId ?? 0,
          restaurantName: bill.restaurant?.restaurantName ?? '',
        ),
      ),
    ).then((feedbackSubmitted) {
      // Refresh bill details after feedback submission
      if (feedbackSubmitted == true) {
        Provider.of<RestaurantsProvider>(context, listen: false).getBillDetails(context).then((billModel) {
          if (billModel?.list != null) {
            // Find the updated bill in the list
            final updatedBill = billModel!.list!.firstWhere(
              (b) => b.id == bill.id,
              orElse: () => bill,
            );
            setState(() {
              _currentBill = updatedBill;
            });
          }
        });
      }
    });
  }
}
