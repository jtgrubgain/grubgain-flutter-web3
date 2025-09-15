import 'package:app/ui/screens/paybill/bill_detail_screen.dart' show BillDetailScreen;
import 'package:app/ui/screens/paybill/components/bill_card_widget.dart';
import 'package:app/ui/screens/paybill/components/bill_model.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class PayBillScreen extends StatelessWidget {
  PayBillScreen({super.key});

  final List<Bill> bills = [
    Bill(
      id: "B101",
      tableName: "Table 7",
      restaurantName: "Spice Villa",
      totalAmount: 1480,
      paymentStatus: "Completed",
      restaurantImage:
          "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",
      dateTime: DateTime.now().subtract(const Duration(days: 1)),
      restaurantLocation: "RW72+GR7, Lucknow, Uttar Pradesh 226005",
      items: [
        OrderItem(
          name: "Paneer Butter Masala",
          category: "Main Course",
          isVeg: true,
          quantity: 2,
          price: 240,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
        OrderItem(
          name: "Chicken Biryani",
          category: "Main Course",
          isVeg: false,
          quantity: 1,
          price: 320,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
        OrderItem(
          name: "Butter Naan",
          category: "Breads",
          isVeg: true,
          quantity: 4,
          price: 40,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
        OrderItem(
          name: "Coke",
          category: "Beverages",
          isVeg: true,
          quantity: 2,
          price: 60,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
      ],
    ),
    Bill(
      id: "B102",
      tableName: "Table 5",
      restaurantName: "Royal Feast",
      restaurantLocation: "RW72+GR7, Lucknow, Uttar Pradesh 226005",
      totalAmount: 980,
      paymentStatus: "Completed",
      restaurantImage:
          "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",

      dateTime: DateTime.now().subtract(const Duration(days: 2)),

      items: [
        OrderItem(
          name: "Veg Fried Rice",
          category: "Main Course",
          isVeg: true,
          quantity: 1,
          price: 180,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
        OrderItem(
          name: "Chicken Curry",
          category: "Main Course",
          isVeg: false,
          quantity: 1,
          price: 300,
          imageUrl:
              "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text("My Bills", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 20)),
        elevation: 0,
        backgroundColor: ColorResources.appColor,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: bills.length,
        itemBuilder: (context, index) {
          final bill = bills[index];

          return BillCard(
            bill: bill,
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => BillDetailScreen(bill: bill)));
            },
          );
        },
      ),
    );
  }
}
