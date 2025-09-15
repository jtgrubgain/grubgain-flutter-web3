import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';

class BannerView extends StatefulWidget {
  const BannerView({
    super.key,
    required this.imageUrls,
    this.height = 180,
    this.borderRadius = 12,
    this.autoScroll = true,
    this.scrollInterval = const Duration(seconds: 3),
  });

  final List<String> imageUrls;
  final double height;
  final double borderRadius;
  final bool autoScroll;
  final Duration scrollInterval;

  @override
  State<BannerView> createState() => _BannerViewState();
}

class _BannerViewState extends State<BannerView> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Auto scroll
    if (widget.autoScroll) {
      Future.delayed(widget.scrollInterval, _autoScroll);
    }
  }

  void _autoScroll() {
    if (!mounted || widget.imageUrls.isEmpty) return;

    int nextPage = (_currentIndex + 1) % widget.imageUrls.length;
    _pageController.animateToPage(nextPage, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    Future.delayed(widget.scrollInterval, _autoScroll);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: widget.height,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  image: DecorationImage(image: NetworkImage(widget.imageUrls[index]), fit: BoxFit.cover),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // Dots Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.imageUrls.length, (index) {
            bool isActive = index == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 5,
              width: isActive ? 10 : 6,
              decoration: BoxDecoration(
                color: isActive ? ColorResources.appColorBlue : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(12),
              ),
            );
          }),
        ),
      ],
    );
  }
}
