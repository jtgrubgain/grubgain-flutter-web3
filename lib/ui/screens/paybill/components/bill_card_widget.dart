import 'package:app/models/bill_model.dart';
import 'package:app/ui/screens/paybill/components/bill_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class BillCard extends StatelessWidget {
  final ListElement bill;
  final VoidCallback onTap;

  const BillCard({super.key, required this.bill, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final formattedDate = bill.createdAt != null ? DateFormat('dd MMM yyyy, hh:mm a').format(bill.createdAt!) : "Date not available";

    final totalItems = bill.restaurant != null ? bill.restaurant!.id ?? 0 : 0; // Replace with actual item count if available

    final rawStatus = (bill.status ?? 'pending').toString().trim();
    final statusLower = rawStatus.toLowerCase();
    final statusLabel = rawStatus.isNotEmpty ? '${rawStatus[0].toUpperCase()}${rawStatus.substring(1)}' : 'Pending';

    Color statusBg;
    Color statusText;
    if (statusLower.contains('complete') || statusLower.contains('done') || statusLower.contains('paid')) {
      statusBg = Colors.green.shade50;
      statusText = Colors.green.shade800;
    } else if (statusLower.contains('pending')) {
      statusBg = Colors.orange.shade50;
      statusText = Colors.orange.shade800;
    } else if (statusLower.contains('failed') || statusLower.contains('cancel')) {
      statusBg = Colors.red.shade50;
      statusText = Colors.red.shade800;
    } else {
      statusBg = Colors.grey.shade100;
      statusText = Colors.grey.shade800;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFF9F9F9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Restaurant Name
              Text(
                bill.restaurant?.restaurantName ?? "Restaurant not available",
                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.deepOrange),
              ),
              const SizedBox(height: 6),

              // Restaurant Location
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_on, size: 14, color: Colors.black54),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      bill.restaurant?.address ?? "Location not available",
                      style: GoogleFonts.inter(fontSize: 12, color: Colors.black54),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Bill ID & Total
              Row(
                children: [
                  Text(
                    bill.invoiceId ?? "Invoice N/A",
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black87),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(16)),
                    child: Text(
                      statusLabel,
                      style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: statusText),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "₹${bill.totalAmount ?? '0'}",
                    style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.black87),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.black38),
                ],
              ),

              const SizedBox(height: 10),

              // Date
              Text(formattedDate, style: GoogleFonts.inter(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
