import 'package:app/helper/auth_helper.dart';
import 'package:app/helper/sized_box.dart';
import 'package:app/provider/location_provider.dart';
import 'package:app/provider/restaurants_provider.dart';
import 'package:app/provider/user_provider.dart';
import 'package:app/ui/screens/homescreen/components/community_widget.dart';
import 'package:app/ui/screens/homescreen/components/home_banner_widgetd.dart';
import 'package:app/ui/screens/homescreen/components/location_dropdown.dart';
import 'package:app/ui/screens/restaurant/component/restaurant_card.dart';
import 'package:app/ui/screens/restaurant/restaurant_detail_screen.dart';
import 'package:app/ui/screens/restaurant/restaurant_list_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  fetchData() async {
    final futures = [
      Provider.of<LocationServiceProvider>(context, listen: false).activeLocations(context),
      Provider.of<RestaurantsProvider>(context, listen: false).restaurantList(context, searchController.text),
    ];
    
    // Only fetch customer profile if user is logged in
    if (AuthHelper.isLoggedIn(context)) {
      futures.add(Provider.of<UserProvider>(context, listen: false).customerProfile(context));
    }
    
    await Future.wait(futures);
  }

  String? selectedLocation;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: RefreshIndicator(
            onRefresh: () {
              return Provider.of<RestaurantsProvider>(context, listen: false).restaurantList(context, searchController.text);
            },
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
                        Consumer<LocationServiceProvider>(
                          builder: (context, details, c) {
                            if (details.cityListModel?.list == null) {
                              return SizedBox();
                            }
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: LocationSelector(
                                          locations: [
                                            "All",
                                            ...details.cityListModel!.list!.map((city) => city.city!).toList()
                                          ],
                                          onLocationSelected: (location) {
                                            print("Selected Location: $location");
                                            // Update selected location in provider
                                            details.updateSelectedLocation(location);
                                            // Fetch restaurant list for the selected city
                                            // If "All" is selected, restaurantList will send empty string to API
                                            Provider.of<RestaurantsProvider>(context, listen: false).restaurantList(context, searchController.text);
                                          },
                                        ),
                                      ),

                                      10.widthBox,

                                      // const Spacer(),
                                      // OutlinedButton(
                                      //   style: OutlinedButton.styleFrom(
                                      //     side: const BorderSide(color: Colors.white, width: 1),
                                      //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      //     padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 0),
                                      //   ),
                                      //   onPressed: () {},
                                      //   child: Row(
                                      //     mainAxisSize: MainAxisSize.min,
                                      //     children: [
                                      //       Image.asset(Images.crown, height: 16, color: ColorResources.appColorOrage),
                                      //       const SizedBox(width: 6),
                                      //       const Text(
                                      //         "Be Prime",
                                      //         style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                                      //       ),
                                      //     ],
                                      //   ),
                                      // ),
                                    ],
                                  ),

                                  const SizedBox(height: 12),

                                  // Search box
                                  TextField(
                                    readOnly: true,

                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantListScreen(focusSearch: true)));
                                    },
                                    onChanged: (value) {},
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
                            );
                          },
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
         
                // const SizedBox(height: 12),
                // SizedBox(
                //   height: 120,
                //   child: Row(
                //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                //     children: [
                //       CategoryCardWidget(
                //         title: "Walk-In",
                //         subtitle: "Upto 40% Off",
                //         imagePath: Images.walkInHotel,
                //         borderColor: ColorResources.appColorOrage,
                //       ),
                //       CategoryCardWidget(
                //         title: "Prime Dining",
                //         subtitle: "Min. 25% Off",
                //         imagePath: Images.dinnerTable,
                //         borderColor: ColorResources.appColorBlue,
                //       ),
                //       CategoryCardWidget(
                //         title: "Near Me",
                //         subtitle: "Explore & Dine",
                //         imagePath: Images.nearRestaurant,
                //         borderColor: ColorResources.appColorGreen,
                //       ),
                //     ],
                //   ),
                // ),

                const SizedBox(height: 20),

                BannerView(
                  imageUrls: [
                    "https://images.squarespace-cdn.com/content/v1/53b839afe4b07ea978436183/1daa9086-0f1d-4d65-86b5-4a15a36d08d4/traditional-food-around-the-world-Travlinmad.jpg",
                    "https://www.shutterstock.com/image-vector/pepperoni-cheese-pizza-banner-ads-260nw-1519934609.jpg",
                    "https://img.freepik.com/free-psd/restaurant-banner-template-with-photo_23-2149010535.jpg?semt=ais_hybrid&w=740&q=80",
                  ],

                  height: 100,
                ),

                const SizedBox(height: 20),
                Consumer<UserProvider>(
                  builder: (context, details, child) {
                    final isLoggedIn = AuthHelper.isLoggedIn(context);
                    final customerName = details.customerModel?.details?.customerName;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        isLoggedIn && customerName != null 
                            ? "$customerName, What's Your Pick?"
                            : "What's Your Pick?",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    );
                  },
                ),
                15.heightBox,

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
                Consumer<RestaurantsProvider>(
                  builder: (context, details, child) {
                    return SizedBox(
                      height: 240,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: details.restaurantListModel?.lists?.length ?? 0,
                        itemBuilder: (context, index) {
                          final restaurant = details.restaurantListModel?.lists?[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantDetailPage(id: restaurant?.id)));
                            },

                            child: RestaurantCard(
                              name: restaurant?.restaurantName ?? "",
                              offer: restaurant?.offer ?? "",
                              address: restaurant?.address ?? "",
                              distance: "",
                              rating: restaurant?.rating ?? "",
                              imagePath: restaurant?.image ?? '',
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                20.heightBox,
                CommunityWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
