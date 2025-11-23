import 'package:app/helper/auth_helper.dart';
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

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _SliverAppBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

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

class _RestaurantDetailPageState extends State<RestaurantDetailPage> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  List<MenuList> allDishes = [];
  List<MenuList> filteredDishes = [];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchRestaurantDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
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

  int get totalItems => allDishes.fold(0, (sum, dish) => sum + dish.qty);
  
  int _getPriceAsInt(dynamic price) {
    if (price is int) return price;
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }
  
  int get totalAmount => allDishes.fold(0, (sum, dish) => sum + (dish.qty * _getPriceAsInt(dish.price)));

  void _increaseQty(MenuList dish) {
    if (!AuthHelper.requireLogin(context, message: 'Please login to add menu items to your cart.')) {
      return;
    }
    setState(() {
      dish.qty = dish.qty + 1;
    });
  }

  void _decreaseQty(MenuList dish) {
    setState(() {
      if (dish.qty > 0) dish.qty = dish.qty - 1;
    });
  }

  Future<void> _uploadBillImage() async {
    if (!AuthHelper.requireLogin(context, message: 'Please login to upload bill images.')) {
      return;
    }
    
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
                    if (!AuthHelper.requireLogin(context, message: 'Please login to proceed with your order.')) {
                      return;
                    }
                    final selectedDishes = allDishes.where((d) => d.qty > 0).toList();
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
          body: NestedScrollView(
            headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
              return [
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

                /// 🔹 Restaurant Info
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
                            if (details.offer != null && details.offer! > 0)
                              Text(
                                "${details.offer}% Off",
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                              ),
                          ],
                        ),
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
                      ],
                    ),
                  ),
                ),

                /// 🔹 Tabs
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SliverAppBarDelegate(
                    TabBar(
                      controller: _tabController,
                      labelColor: ColorResources.appColor,
                      unselectedLabelColor: Colors.grey,
                      indicatorColor: ColorResources.appColor,
                      tabs: const [
                        Tab(text: "Offers"),
                        Tab(text: "Menu"),
                        Tab(text: "Photos"),
                        Tab(text: "About"),
                      ],
                    ),
                  ),
                ),
              ];
            },
            body: TabBarView(
              controller: _tabController,
              children: [
                // Offers Tab
                _buildOffersTab(details),
                // Menu Tab
                _buildMenuTab(),
                // Photos Tab
                _buildPhotosTab(photos),
                // About Tab
                _buildAboutTab(details),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOffersTab(RestaurantInfo details) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (details.offer != null && details.offer! > 0)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${details.offer}% Off On Entire Bill",
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "To Claim: Pay on the App",
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      "Selected",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            )
          else
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text(
                  "No offers available at the moment",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SearchBarWidget(controller: _searchController, onChanged: _filterDishes),
        ),
        Expanded(
          child: filteredDishes.isEmpty
              ? const Center(
                  child: Text(
                    "No dishes available",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredDishes.length,
                  itemBuilder: (context, index) {
                    final dish = filteredDishes[index];
                    return MenuItemCard(
                      category: dish.dishType ?? "",
                      dish: dish,
                      onDecrease: () => _decreaseQty(dish),
                      onIncrease: () => _increaseQty(dish),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPhotosTab(List<PhotosList> photos) {
    if (photos.isEmpty) {
      return const Center(
        child: Text(
          "No photos available",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CachedNetworkImage(
            imageUrl: photos[index].image ?? "",
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey.shade300,
              child: const Icon(Icons.image_not_supported, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAboutTab(RestaurantInfo details) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(Icons.access_time, "Opening Hours", "Monday - Sunday: 11:00 AM - 11:00 PM"),
          const Divider(height: 32),
          if (details.address != null && details.address!.isNotEmpty)
            _buildInfoRow(Icons.location_on, "Address", "${details.address}, ${details.city ?? ''}"),
          if (details.mobile != null && details.mobile!.isNotEmpty) ...[
            const Divider(height: 32),
            _buildInfoRow(Icons.phone, "Contact", details.mobile ?? ""),
          ],
          if (details.email != null && details.email!.isNotEmpty) ...[
            const Divider(height: 32),
            _buildInfoRow(Icons.email, "Email", details.email ?? ""),
          ],
          if (details.rating != null && details.rating!.isNotEmpty) ...[
            const Divider(height: 32),
            _buildInfoRow(Icons.star, "Rating", details.rating ?? ""),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: ColorResources.appColor, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
