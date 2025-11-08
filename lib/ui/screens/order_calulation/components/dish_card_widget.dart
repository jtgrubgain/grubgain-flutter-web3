import 'package:app/models/retaurant_detail_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DishList extends StatelessWidget {
  final List<MenuList> dishes;

  const DishList({super.key, required this.dishes});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: dishes.length,
      itemBuilder: (context, index) => DishCard(dish: dishes[index]),
    );
  }
}

class DishCard extends StatelessWidget {
  final MenuList dish;

  const DishCard({super.key, required this.dish});

  @override
  Widget build(BuildContext context) {
    int _getPriceAsInt(dynamic price) {
      if (price is int) return price;
      if (price is String) return int.tryParse(price) ?? 0;
      return 0;
    }
    
    final price = _getPriceAsInt(dish.price);
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: dish.image ?? '',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 70,
                  height: 70,
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.fastfood, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dish.menuName ?? '', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text("₹$price x ${dish.qty}", style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[700])),
                ],
              ),
            ),
            Text("₹${price * (dish.qty ?? 0)}", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
