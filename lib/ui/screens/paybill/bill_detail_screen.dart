import 'package:app/helper/sized_box.dart';
import 'package:app/ui/screens/paybill/components/bill_model.dart';
import 'package:app/ui/screens/payment/payment_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BillDetailScreen extends StatelessWidget {
  final Bill bill;
  const BillDetailScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    double taxPercent = 0.05; // 5% tax for example
    double taxAmount = bill.totalAmount * taxPercent;
    double grandTotal = bill.totalAmount + taxAmount;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Bill Details"), backgroundColor: ColorResources.appColorOrage, foregroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Restaurant Image & Name
            Container(
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: DecorationImage(image: NetworkImage(bill.restaurantImage!), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                bill.restaurantName,
                style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.deepOrange),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, size: 14, color: Colors.black54),
                const SizedBox(width: 4),
                // Use Expanded so text wraps
                Expanded(
                  child: Text(
                    bill.restaurantLocation ?? "Location not available",
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                    softWrap: true,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            // Bill Info Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Bill ID: ${bill.id}", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                Text("Table: ${bill.tableName}", style: GoogleFonts.inter(fontSize: 13, color: Colors.black54)),
              ],
            ),
            const SizedBox(height: 16),

            // Order Summary Title
            Align(
              alignment: Alignment.centerLeft,
              child: Text("Order Summary", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 12),

            // Order Items
            Expanded(
              child: ListView.separated(
                itemCount: bill.items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = bill.items[index];
                  return _buildOrderItem(item);
                },
              ),
            ),

            const Divider(thickness: 1),
            const SizedBox(height: 8),

            // Tax & Total
            _buildPriceRow("Subtotal", bill.totalAmount),
            _buildPriceRow("Tax (5%)", taxAmount),
            const Divider(thickness: 1),
            _buildPriceRow("Grand Total", grandTotal, isBold: true),
            const SizedBox(height: 16),

            // Inside Column -> before 20.heightBox
            bill.paymentStatus.toLowerCase() != "completed"
                ? ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Proceeding to Payment...")));
                      Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: ColorResources.appColorBlue,
                    ),
                    child: Text(
                      "Pay Now",
                      style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 26),
                      const SizedBox(width: 8),
                      Text(
                        "Payment Completed",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.green),
                      ),
                    ],
                  ),
            20.heightBox,
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItem(OrderItem item) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
          ),

          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: item.isVeg ? const Color(0xFF4CAF50) : const Color(0xFFE53E3E), width: 1.5),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(color: item.isVeg ? const Color(0xFF4CAF50) : const Color(0xFFE53E3E), shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
      title: Text(item.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
      subtitle: Text(item.category, style: GoogleFonts.inter(color: Colors.black54, fontSize: 13)),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("₹${item.price.toStringAsFixed(2)} x ${item.quantity}", style: GoogleFonts.inter(fontSize: 13, color: Colors.black54)),
          Text("₹${(item.price * item.quantity).toStringAsFixed(2)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
          Text("₹${amount.toStringAsFixed(2)}", style: GoogleFonts.poppins(fontSize: 14, fontWeight: isBold ? FontWeight.w600 : FontWeight.w400)),
        ],
      ),
    );
  }
}
