import 'package:app/ui/screens/order_calulation/order_summary_page.dart';
import 'package:app/ui/screens/restaurant/component/menu_item_widget.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';

/// 🔍 Custom search bar widget
class SearchBarWidget extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchBarWidget({super.key, required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: const InputDecoration(border: InputBorder.none, hintText: "Search dishes..."),
            ),
          ),
        ],
      ),
    );
  }
}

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

  late List<Map<String, dynamic>> flatList;
  List<Map<String, dynamic>> filteredList = [];

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _generateFlatList();
    filteredList = flatList;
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

  void _filterDishes(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredList = flatList;
      });
      return;
    }

    final List<Map<String, dynamic>> tempList = [];
    dishesByCategory.forEach((category, dishes) {
      final matches = dishes.where((dish) => dish["name"].toLowerCase().contains(query.toLowerCase())).toList();
      if (matches.isNotEmpty) {
        tempList.add({"type": "header", "title": category});
        for (var dish in matches) {
          tempList.add({"type": "dish", "category": category, "data": dish});
        }
      }
    });

    setState(() {
      filteredList = tempList;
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
            iconTheme: const IconThemeData(color: Colors.white),
            backgroundColor: ColorResources.appColor,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.name, style: const TextStyle(color: Colors.white)),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(widget.imagePath, fit: BoxFit.cover),
                  Container(color: Colors.black26),
                ],
              ),
            ),
          ),

          /// Restaurant Info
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

                  /// 🔍 Search bar
                  SearchBarWidget(controller: _searchController, onChanged: _filterDishes),

                  const Divider(),
                  const Text("Dishes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          /// Dishes List (Filtered)
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final item = filteredList[index];
              if (item["type"] == "header") {
                return buildCategoryHeader(item["title"]);
              } else {
                final dish = item["data"];
                final category = item["category"];
                return MenuItemCard(
                  category: category,
                  dish: dish,
                  onDecrease: () => _decreaseQty(category, dish),
                  onIncrease: () => _increaseQty(category, dish),
                );
              }
            }, childCount: filteredList.length),
          ),
        ],
      ),
    );
  }
}
