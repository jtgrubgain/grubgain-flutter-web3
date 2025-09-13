import 'package:app/ui/screens/restaurant/component/restaurant_card.dart';
import 'package:app/ui/screens/restaurant/restaurant_detail_screen.dart';
import 'package:flutter/material.dart';

// import RestaurantCard from your widget file
// import 'restaurant_card.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Restaurants"), centerTitle: true),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        scrollDirection: Axis.vertical,
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final r = restaurants[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => RestaurantDetailPage(
                    name: r["name"]!,
                    imagePath: r["imagePath"]!,
                    rating: r["rating"]!,
                    address: r["address"]!,
                    offer: r["offer"]!,
                  ),
                ),
              );
            },
            child: RestaurantCard(
              name: r["name"]!,
              offer: r["offer"]!,
              address: r["address"]!,
              distance: r["distance"]!,
              rating: r["rating"]!,
              imagePath: r["imagePath"]!,
            ),
          );
        },
      ),
    );
  }
}
