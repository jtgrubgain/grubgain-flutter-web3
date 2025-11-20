import 'package:app/helper/sized_box.dart';
import 'package:app/models/retaurant_detail_model.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/ui/screens/order_calulation/order_summary_page.dart';
import 'package:app/ui/screens/restaurant/component/menu_item_widget.dart';
import 'package:app/utils/color_constant.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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
  final dynamic id;

  const RestaurantDetailPage({super.key, required this.id});

  @override
  State<RestaurantDetailPage> createState() => _RestaurantDetailPageState();
}

class _RestaurantDetailPageState extends State<RestaurantDetailPage> {
  final TextEditingController _searchController = TextEditingController();
  List<MenuList> allDishes = [];
  List<MenuList> filteredDishes = [];

  @override
  void initState() {
    super.initState();
    _fetchRestaurantDetails();
  }

  Future<void> _fetchRestaurantDetails() async {
    final provider = Provider.of<RestaurantsProvider>(context, listen: false);
    await provider.restaurantDetail(context, widget.id);

    final menu = provider.restaurantDetailModel?.menuList ?? [];
    setState(() {
      allDishes = menu;
      filteredDishes = menu;
    });
  }

  void _filterDishes(String query) {
    if (query.isEmpty) {
      setState(() => filteredDishes = allDishes);
      return;
    }
    setState(() {
      filteredDishes = allDishes.where((dish) => (dish.menuName ?? '').toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  int get totalItems => allDishes.fold(0, (sum, dish) => sum + (dish.qty ?? 0));
  
  int _getPriceAsInt(dynamic price) {
    if (price is int) return price;
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }
  
  int get totalAmount => allDishes.fold(0, (sum, dish) => sum + ((dish.qty ?? 0) * _getPriceAsInt(dish.price)));

  void _increaseQty(MenuList dish) {
    setState(() {
      dish.qty = (dish.qty ?? 0) + 1;
    });
  }

  void _decreaseQty(MenuList dish) {
    setState(() {
      if ((dish.qty ?? 0) > 0) dish.qty = (dish.qty ?? 0) - 1;
    });
  }

  Future<void> _uploadBillImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        final provider = Provider.of<RestaurantsProvider>(context, listen: false);
        final details = provider.restaurantDetailModel?.details;
        if (details != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderSummaryPage(
                restaurant: details,
                selectedDishes: [],
                billImage: File(image.path),
              ),
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantsProvider>(
      builder: (context, provider, child) {
        final details = provider.restaurantDetailModel?.details;
        final photos = provider.restaurantDetailModel?.photosList ?? [];

        print(details?.toJson());

        if (details == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          backgroundColor: Colors.white,
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          floatingActionButton: totalItems > 0
              ? GestureDetector(
                  onTap: () {
                    final selectedDishes = allDishes.where((d) => (d.qty ?? 0) > 0).toList();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderSummaryPage(restaurant: details, selectedDishes: selectedDishes),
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
              /// 🔹 Restaurant Banner
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                iconTheme: const IconThemeData(color: Colors.white),
                backgroundColor: ColorResources.appColor,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(details.restaurantName ?? "", style: const TextStyle(color: Colors.white)),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: details.image ?? "",
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(color: Colors.grey),
                      ),
                      Container(color: Colors.black26),
                    ],
                  ),
                ),
              ),

              /// 🔹 Restaurant Info + Search
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(details.restaurantName ?? "", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text("${details.address ?? ''}, ${details.city ?? ''}", style: const TextStyle(fontSize: 14, color: Colors.grey)),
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
                                Text(details.rating ?? "0", style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            details.offer?.toString() ?? "",
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                          ),
                        ],
                      ),

                      /// 🔹 Photos Gallery
                      if (photos.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: photos.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CachedNetworkImage(
                                  imageUrl: photos[index].image ?? "",
                                  width: 120,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) => Container(color: Colors.grey),
                                ),
                              );
                            },
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),
                      // Upload Bill Button
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ElevatedButton.icon(
                          onPressed: _uploadBillImage,
                          icon: const Icon(Icons.upload_file, color: Colors.white),
                          label: const Text("Upload Bill", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorResources.appColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      SearchBarWidget(controller: _searchController, onChanged: _filterDishes),
                      const Divider(),
                      const Text("Dishes", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),

              /// 🔹 Dishes List
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final dish = filteredDishes[index];
                  return MenuItemCard(
                    category: dish.dishType ?? "",
                    dish: dish,
                    onDecrease: () => _decreaseQty(dish),
                    onIncrease: () => _increaseQty(dish),
                  );
                }, childCount: filteredDishes.length),
              ),
              SliverToBoxAdapter(child: 100.heightBox),
            ],
          ),
        );
      },
    );
  }
}
