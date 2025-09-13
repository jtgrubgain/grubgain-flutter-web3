import 'package:app/ui/screens/restaurant/component/restaurant_card.dart';
import 'package:app/ui/screens/restaurant/restaurant_list_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

  // Example restaurant data list
  final List<Map<String, String>> restaurants = [
    {
      "name": "The Brasserie BY HILT",
      "offer": "50% Off",
      "address": "Hilton Mumbai International Airport",
      "distance": "41.9 km",
      "rating": "4.2",
      "imagePath": "https://b.zmtcdn.com/data/pictures/chains/3/18388053/51cf81e13ca4b92450294431f9bfce02.jpg?fit=around|960:500&crop=960:500;*,*",
    },
    {
      "name": "Liv Wid",
      "offer": "25% Off",
      "address": "Bandra Kurla Complex",
      "distance": "12 km",
      "rating": "4.5",
      "imagePath": "https://b.zmtcdn.com/data/pictures/2/19545382/3849aafaeafdfa733f23f7e70fb608ab_o2_featured_v2.jpg",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    height: 280,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.black87, Colors.red, Colors.black],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Compact My Location + Location Row
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: Colors.white, size: 22),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: const [
                                      Text(
                                        "My Location",
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white70),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        "Kalyan, Thane Region",
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.keyboard_arrow_down, color: Colors.white),

                                const Spacer(),

                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.white, width: 1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                                  ),
                                  onPressed: () {},
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(Images.crown, height: 16, color: ColorResources.appColorOrage),
                                      const SizedBox(width: 6),
                                      const Text(
                                        "Be Prime",
                                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Search box
                            TextField(
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.all(10),
                                hintText: "Search restaurants, locations or cuisines",
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: Colors.grey.shade200,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Banner
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        height: 130,
                        width: double.infinity,
                        decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(12)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            "https://img.freepik.com/free-psd/modern-banner-breakfast-restaurant_23-2148351348.jpg?semt=ais_hybrid&w=740",
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Categories
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: const Text("Amit, What's Your Pick?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                // height: 100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _categoryCard("Walk-In", "Upto 40% Off", Images.walkInHotel, borderColor: ColorResources.appColorOrage),
                    _categoryCard("Prime Dining", "Min. 25% Off", Images.dinnerTable, borderColor: ColorResources.appColorBlue),
                    _categoryCard("Near Me", "Explore & Dine", Images.nearRestaurant, borderColor: ColorResources.appColorGreen),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Restaurants
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Restaurants", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantListScreen()));
                      },
                      child: Text("View All", style: TextStyle(color: ColorResources.appColorOrage)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: restaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = restaurants[index];
                    return RestaurantCard(
                      name: restaurant["name"]!,
                      offer: restaurant["offer"]!,
                      address: restaurant["address"]!,
                      distance: restaurant["distance"]!,
                      rating: restaurant["rating"]!,
                      imagePath: restaurant["imagePath"]!,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _categoryCard(
    String title,
    String subtitle,
    String imagePath, {
    Color borderColor = Colors.grey, // default border color
  }) {
    return Container(
      width: 100,
      height: 100,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.only(top: 10, right: 5, left: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // push image to bottom
        children: [
          Column(
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          Image.asset(imagePath, height: 40, fit: BoxFit.contain),
        ],
      ),
    );
  }
}
