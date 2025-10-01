import 'package:app/models/restaurant_list_model.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/ui/screens/restaurant/component/restaurant_card.dart';
import 'package:app/ui/screens/restaurant/restaurant_detail_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key});

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  final List<Map<String, String>> restaurants = [
    {
      "name": "Pizza Hut",
      "offer": "20% OFF",
      "address": "Gomti Nagar, Lucknow",
      "distance": "2.5 km",
      "rating": "4.3",
      "imagePath": "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",
    },
    {
      "name": "Barbeque Nation",
      "offer": "15% OFF",
      "address": "Hazratganj, Lucknow",
      "distance": "3.0 km",
      "rating": "4.5",
      "imagePath": "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",
    },
    {
      "name": "Domino’s Pizza",
      "offer": "30% OFF",
      "address": "Alambagh, Lucknow",
      "distance": "4.2 km",
      "rating": "4.1",
      "imagePath": "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",
    },
  ];

  List<RetaurantItem> filteredRestaurants = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    filteredRestaurants = Provider.of<RestaurantsProvider>(context, listen: false).restaurantListModel?.lists ?? []; // Initially show all
  }

  void _filterRestaurants(String query) {
    final results =
        Provider.of<RestaurantsProvider>(context, listen: false).restaurantListModel?.lists?.where((r) {
          final name = r.restaurantName!.toLowerCase();
          final address = r.address!.toLowerCase();
          return name.contains(query.toLowerCase()) || address.contains(query.toLowerCase());
        }).toList() ??
        [];

    setState(() {
      filteredRestaurants = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: ColorResources.appColor,
        title: const Text("Restaurants"),
        // centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: _filterRestaurants,
              decoration: InputDecoration(
                hintText: "Search restaurants...",
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      body: filteredRestaurants.isEmpty
          ? const Center(
              child: Text("No restaurants found", style: TextStyle(color: Colors.black54)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredRestaurants.length,
              itemBuilder: (context, index) {
                final r = filteredRestaurants[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantDetailPage(id: r.id)));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: RestaurantCard(
                      distance: "",
                      name: r.restaurantName ?? "",
                      imagePath: r.image ?? "",
                      rating: r.rating ?? "",
                      address: r.address ?? "",
                      offer: r.offer ?? "",
                    ),
                  ),
                );
              },
            ),
    );
  }
}
