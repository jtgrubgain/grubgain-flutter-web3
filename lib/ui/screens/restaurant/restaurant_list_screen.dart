import 'package:app/models/restaurant_list_model.dart';
import 'package:app/provider/location_provider.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/ui/screens/homescreen/components/location_dropdown.dart';
import 'package:app/ui/screens/restaurant/component/restaurant_card.dart';
import 'package:app/ui/screens/restaurant/restaurant_detail_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RestaurantListScreen extends StatefulWidget {
  const RestaurantListScreen({super.key, this.focusSearch = false, this.isPayBill = false});
  final bool focusSearch;
  final bool isPayBill;

  @override
  State<RestaurantListScreen> createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  List<RetaurantItem> filteredRestaurants = [];
  final TextEditingController _searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();
  String _currentSearch = "";
  String? _currentCity;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.focusSearch) {
      searchFocusNode.requestFocus();
    }
    
    // Get current city from location provider
    final locationProvider = Provider.of<LocationServiceProvider>(context, listen: false);
    _currentCity = locationProvider.selectedLocation;
    
    // Load restaurants from API with current city and empty search
    _loadRestaurantsFromAPI(_currentCity ?? "", "");
  }

  Future<void> _loadRestaurantsFromAPI(String city, String search) async {
    print("_loadRestaurantsFromAPI called with city: $city, search: $search");
    setState(() {
      _isLoading = true;
    });

    try {
      final restaurantsProvider = Provider.of<RestaurantsProvider>(context, listen: false);
      final locationProvider = Provider.of<LocationServiceProvider>(context, listen: false);
      print("About to call API with city from provider: ${locationProvider.selectedLocation}, search: $search");
      
      await restaurantsProvider.restaurantList(context, search);
      
      print("API call completed. Restaurants count: ${restaurantsProvider.restaurantListModel?.lists?.length ?? 0}");
      
      setState(() {
        filteredRestaurants = restaurantsProvider.restaurantListModel?.lists ?? [];
        _isLoading = false;
      });
    } catch (e) {
      print("Error calling API: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _filterRestaurants(String query) {
    setState(() {
      _currentSearch = query;
    });
    
    // Call API with city and search query
    _loadRestaurantsFromAPI(_currentCity ?? "", query);
  }

  void _onCityChanged(String city) {
    print("_onCityChanged called with city: $city");
    setState(() {
      _currentCity = city;
    });
    
    // Update selected location in LocationServiceProvider
    final locationProvider = Provider.of<LocationServiceProvider>(context, listen: false);
    locationProvider.updateSelectedLocation(city);
    print("Updated LocationServiceProvider.selectedLocation to: ${locationProvider.selectedLocation}");
    
    // Call API with new city and current search
    print("Calling _loadRestaurantsFromAPI with city: $city, search: $_currentSearch");
    _loadRestaurantsFromAPI(city, _currentSearch);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: ColorResources.appColor,
        title: const Text("Restaurants"),
        automaticallyImplyLeading: !widget.isPayBill,
        actions: [
          Consumer<LocationServiceProvider>(
            builder: (context, details, child) {
              return SizedBox(
                width: 130,
                child: LocationSelector(
                  showOnlyDropdown: true,
                  locations: [
                    "All",
                    ...(details.cityListModel?.list?.map((city) => city.city ?? "").toList() ?? [])
                  ],
                  onLocationSelected: (location) {
                    print("LocationSelector callback triggered with: $location");
                    _onCityChanged(location);
                  },
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              focusNode: searchFocusNode,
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
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : filteredRestaurants.isEmpty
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
