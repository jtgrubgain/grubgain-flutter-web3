import 'package:flutter/material.dart';

class OrderSummaryPage extends StatelessWidget {
  final String restaurantName;
  final List<Map<String, dynamic>> selectedDishes;

  const OrderSummaryPage({super.key, required this.restaurantName, required this.selectedDishes});

  double get taxRate => 0.05; // 5% GST

  int get totalItems => selectedDishes.fold(0, (sum, dish) => sum + (dish["qty"] as int));

  int get subTotal => selectedDishes.fold(0, (sum, dish) => sum + (dish["price"] as int) * (dish["qty"] as int));

  double get taxAmount => subTotal * taxRate;

  double get totalAmount => subTotal + taxAmount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Summary")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(restaurantName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // Dish list
            Expanded(
              child: ListView.builder(
                itemCount: selectedDishes.length,
                itemBuilder: (context, index) {
                  final dish = selectedDishes[index];
                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Dish image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(dish["image"], width: 70, height: 70, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 12),

                          // Dish info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dish["name"], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text("₹${dish["price"]} x ${dish["qty"]}", style: const TextStyle(fontSize: 14, color: Colors.grey)),
                              ],
                            ),
                          ),

                          // Subtotal per dish
                          Text("₹${dish["price"] * dish["qty"]}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const Divider(thickness: 1.2),

            // Summary / totals
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Subtotal: ₹$subTotal", style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("GST (5%): ₹${taxAmount.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text("Total Items: $totalItems", style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    "Total Amount: ₹${totalAmount.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
