import 'package:app/models/retaurant_detail_model.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MenuItemCard extends StatelessWidget {
  final String category;
  final MenuList dish;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  const MenuItemCard({super.key, required this.category, required this.dish, required this.onIncrease, required this.onDecrease});

  bool get isVeg => category.toLowerCase() == "vegetarian";

  int _getPriceAsInt(dynamic price) {
    if (price is int) return price;
    if (price is String) return int.tryParse(price) ?? 0;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            /// Dish Details Section
            Expanded(
              child: Padding(padding: const EdgeInsets.all(16), child: _buildDishInfo()),
            ),

            /// Dish Image Section
            _buildDishImage(),
          ],
        ),
      ),
    );
  }

  Widget _buildDishInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Veg/Non-Veg + Dish Name
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // _buildVegIndicator(),
            // const SizedBox(width: 8),
            Expanded(
              child: Text(
                dish.menuName ?? '',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF2D3748), height: 1.2),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        /// Description
        Text(
          dish.shortDesc ?? "A delicious ${category.toLowerCase()} dish crafted with finest ingredients.",
          style: const TextStyle(fontSize: 13, color: Color(0xFF718096), height: 1.4),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        const SizedBox(height: 12),

        /// Price
        Text(
          "₹${_getPriceAsInt(dish.price)}",
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF2D3748)),
        ),

        const SizedBox(height: 16),

        /// Qty Controls
        Row(mainAxisAlignment: MainAxisAlignment.start, children: [_buildQtyControls()]),
      ],
    );
  }

  Widget _buildVegIndicator() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        border: Border.all(color: isVeg ? const Color(0xFF4CAF50) : const Color(0xFFE53E3E), width: 1.5),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: isVeg ? const Color(0xFF4CAF50) : const Color(0xFFE53E3E), shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _buildQtyControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: onDecrease,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.remove, color: Color(0xFFE53E3E), size: 18),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              "${dish.qty ?? 0}",
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: Color(0xFF2D3748)),
            ),
          ),
          GestureDetector(
            onTap: onIncrease,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.add, color: Color(0xFF4CAF50), size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDishImage() {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12)),
          child: CachedNetworkImage(
            imageUrl: dish.image ?? '',
            width: 120,
            height: 140,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(color: Colors.grey.shade300),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 30,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.3), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
