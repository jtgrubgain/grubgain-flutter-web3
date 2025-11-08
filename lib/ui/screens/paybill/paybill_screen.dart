import 'package:app/provider/restaurants_provider.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/ui/screens/paybill/bill_detail_screen.dart';
import 'package:app/ui/screens/paybill/components/bill_card_widget.dart';
import 'package:app/ui/screens/paybill/components/bill_model.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PayBillScreen extends StatefulWidget {
  const PayBillScreen({super.key, this.isOnlyPaid = true});
  final bool isOnlyPaid;
  @override
  State<PayBillScreen> createState() => _PayBillScreenState();
}

class _PayBillScreenState extends State<PayBillScreen> {
  @override
  void initState() {
    super.initState();
    fetchBills();
  }

  fetchBills() async {
    await Provider.of<RestaurantsProvider>(context, listen: false).getBillDetails(context);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantsProvider>(
      builder: (context, details, child) {
        final billList = details.billModel?.list ?? [];

        final filteredList = billList;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            leading: IconButton(onPressed: (){
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Dashboard()), (route) => false);
            }, icon: Icon(Icons.arrow_back_ios_new)),
            title: Text("My Bills", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 20)),
            elevation: 0,
            backgroundColor: ColorResources.appColor,
            foregroundColor: Colors.white,
          ),
          body: filteredList.isEmpty
              ? const Center(child: Text("No bills available"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final bill = filteredList[index];

                 

                    return BillCard(
                      bill: bill,
                      onTap: () {
                        print(bill.invoiceId);
                        Navigator.push(context, MaterialPageRoute(builder: (_) => BillDetailScreen(bill: bill)));
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
