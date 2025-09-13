import 'package:app/ui/screens/order_calulation/order_summary_page.dart';
import 'package:flutter/material.dart';

class RestaurantDetailPage extends StatefulWidget {
  final String name;
  final String imagePath;
  final String rating;
  final String address;
  final String offer;

  const RestaurantDetailPage({
    super.key,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.address,
    required this.offer,
  });

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final Map<String, List<Map<String, dynamic>>> dishesByCategory = {
    "Vegetarian": [
      {
        "name": "Paneer Butter Masala",
        "price": 180,
        "qty": 0,
        "image":
            "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
      },
      {
        "name": "Veg Burger",
        "price": 120,
        "qty": 0,
        "image":
            "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
      },
    ],
    "Non-Vegetarian": [
      {
        "name": "Chicken Biryani",
        "price": 220,
        "qty": 0,
        "image":
            "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
      },
    ],
    "Beverages": [
      {
        "name": "Cold Coffee",
        "price": 80,
        "qty": 0,
        "image":
            "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
      },
    ],
    "Desserts": [
      {
        "name": "Gulab Jamun",
        "price": 60,
        "qty": 0,
        "image":
            "https://res.cloudinary.com/rainforest-cruises/images/c_fill,g_auto/f_auto,q_auto/w_1120,h_732,c_fill,g_auto/v1661887113/indian-food/indian-food-1120x732.jpg",
      },
    ],
  };

  late final List<Map<String, dynamic>> flatList;

  @override
  void initState() {
    super.initState();
    _generateFlatList();
  }

  void _generateFlatList() {
    flatList = [];
    dishesByCategory.forEach((category, dishes) {
      flatList.add({"type": "header", "title": category});
      for (var dish in dishes) {
        flatList.add({"type": "dish", "category": category, "data": dish});
      }
    });
  }

  int get totalItems {
    int total = 0;
    for (var category in dishesByCategory.values) {
      total += category.fold(0, (sum, dish) => sum + (dish["qty"] as int));
    }
    return total;
  }

  int get totalAmount {
    int total = 0;
    for (var category in dishesByCategory.values) {
      total += category.fold(0, (sum, dish) => sum + (dish["qty"] as int) * (dish["price"] as int));
    }
    return total;
  }

  void _increaseQty(String category, Map<String, dynamic> dish) {
    setState(() {
      dish["qty"]++;
    });
  }

  void _decreaseQty(String category, Map<String, dynamic> dish) {
    setState(() {
      if (dish["qty"] > 0) {
        dish["qty"]--;
      }
    });
  }

  Widget buildCategoryHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
        ],
      ),
    );
  }

  Widget buildDishCard(String category, Map<String, dynamic> dish) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6, offset: const Offset(0, 3))],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
              child: Image.network(dish["image"], width: 110, height: 110, fit: BoxFit.cover),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dish["name"], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text("₹${dish["price"]}", style: const TextStyle(fontSize: 15, color: Colors.black54)),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        decoration: BoxDecoration(color: Colors.red.withOpacity(0.05), borderRadius: BorderRadius.circular(30)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => _decreaseQty(category, dish),
                              icon: const Icon(Icons.remove, color: Colors.red),
                            ),
                            Text("${dish["qty"]}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              onPressed: () => _increaseQty(category, dish),
                              icon: const Icon(Icons.add, color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: totalItems > 0
          ? GestureDetector(
              onTap: () {
                final selectedDishes = dishesByCategory.values.expand((list) => list).where((d) => d["qty"] > 0).toList();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderSummaryPage(restaurantName: widget.name, selectedDishes: selectedDishes),
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.redAccent, Colors.deepOrange]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "$totalItems items | ₹$totalAmount",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const Icon(Icons.shopping_cart, color: Colors.white),
                  ],
                ),
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.name),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.imagePath, fit: BoxFit.cover),
                  Container(color: Colors.black26),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(widget.address, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                        child: Row(
                          children: [
                            const Icon(Icons.star, color: Colors.white, size: 14),
                            const SizedBox(width: 2),
                            Text(widget.rating, style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        widget.offer,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const Text("Dishes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final item = flatList[index];
              if (item["type"] == "header") {
                return buildCategoryHeader(item["title"]);
              } else {
                final dish = item["data"];
                final category = item["category"];
                return buildDishCard(category, dish);
              }
            }, childCount: flatList.length),
          ),
        ],
      ),
    );
  }
}
