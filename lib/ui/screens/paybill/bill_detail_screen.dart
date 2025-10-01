import 'package:app/models/bill_model.dart';
import 'package:app/ui/screens/paybill/components/bill_model.dart';
import 'package:app/ui/screens/payment/payment_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BillDetailScreen extends StatelessWidget {
  final ListElement bill;
  const BillDetailScreen({super.key, required this.bill});

  @override
  Widget build(BuildContext context) {
    double taxPercent = (bill.taxPercent ?? 0) / 100;
    double txnAmount = double.tryParse(bill.txnAmount ?? "0") ?? 0;
    double taxAmount = double.tryParse(bill.taxAmount ?? "0") ?? (txnAmount * taxPercent);
    double tipAmount = double.tryParse(bill.tipAmount ?? "0") ?? 0;
    double totalAmount = double.tryParse(bill.totalAmount ?? "0") ?? (txnAmount + taxAmount + tipAmount);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Bill Details"), backgroundColor: ColorResources.appColorOrage, foregroundColor: Colors.white),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Restaurant Image
              if (bill.restaurant?.restaurantLogo != null)
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    image: DecorationImage(image: NetworkImage(bill.restaurant!.restaurantLogo.toString()), fit: BoxFit.cover),
                  ),
                ),
              const SizedBox(height: 12),

              // Restaurant Name
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  bill.restaurant?.restaurantName ?? "Restaurant",
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.deepOrange),
                ),
              ),
              const SizedBox(height: 8),

              // Restaurant Location
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.black54),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      bill.restaurant?.address ?? "Location not available",
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Bill ID & Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Bill ID: ${bill.invoiceId ?? 'N/A'}", style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
                  Text("Status: ${bill.status ?? 'Pending'}", style: GoogleFonts.inter(fontSize: 13, color: Colors.black54)),
                ],
              ),
              const SizedBox(height: 16),

              // Order Summary Title
              Align(
                alignment: Alignment.centerLeft,
                child: Text("Order Summary", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 12),

              // Order Items (if you have items list in API, otherwise skip)
              // For now, assuming bill has no individual items; you can map API items if available
              Expanded(
                child: bill.restaurant == null
                    ? const Center(child: Text("No order items available"))
                    : ListView(
                        children: [
                          ListTile(
                            title: Text("Transaction Amount", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                            trailing: Text("₹${txnAmount.toStringAsFixed(2)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          ),
                          if (taxAmount > 0)
                            ListTile(
                              title: Text("Tax", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                              trailing: Text("₹${taxAmount.toStringAsFixed(2)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ),
                          if (tipAmount > 0)
                            ListTile(
                              title: Text("Tip", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                              trailing: Text("₹${tipAmount.toStringAsFixed(2)}", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ),
                        ],
                      ),
              ),

              const Divider(thickness: 1),

              // Total Amount
              _buildPriceRow("Grand Total", totalAmount, isBold: true),
              const SizedBox(height: 16),

              // Payment Button / Status
              (bill.status?.toLowerCase() ?? 'pending') != "completed"
                  ? ElevatedButton(
                      onPressed: () {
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
            ],
          ),
        ),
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
