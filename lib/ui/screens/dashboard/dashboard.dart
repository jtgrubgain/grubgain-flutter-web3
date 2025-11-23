import 'package:app/helper/auth_helper.dart';
import 'package:app/helper/set_notification_bar_color.dart';
import 'package:app/ui/screens/account/account_screen.dart';
import 'package:app/ui/screens/homescreen/home_screen.dart';
import 'package:app/ui/screens/restaurant/restaurant_list_screen.dart';
import 'package:app/ui/screens/paybill/paybill_screen.dart';
import 'package:app/ui/screens/feedback/feedback_list_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),
    const PayBillScreen(isOnlyPaid: true),
    HomeScreen(),
    const FeedbackListScreen(),
    const AccountScreen()
  ];

  @override
  void initState() {
    super.initState();

    setNotificationBarColor(Colors.black);
    _selectedIndex = widget.initialIndex;
  }

  void _onItemTapped(int index) {
    // Index 0 is Home - no login required
    // Index 1 is Activity (PayBillScreen) - requires login
    // Index 2 is empty (for floating button)
    // Index 3 is Feedback - requires login
    // Index 4 is Account - requires login
    
    if (index == 0) {
      // Home - no login required
      setState(() {
        _selectedIndex = index;
      });
    } else if (index == 1) {
      // Activity - requires login
      if (AuthHelper.requireLogin(context, message: 'Please login to view your activity and bills.')) {
        setState(() {
          _selectedIndex = index;
        });
      }
    } else if (index == 3) {
      // Feedback - requires login
      if (AuthHelper.requireLogin(context, message: 'Please login to view and submit feedback.')) {
        setState(() {
          _selectedIndex = index;
        });
      }
    } else if (index == 4) {
      // Account - requires login
      if (AuthHelper.requireLogin(context, message: 'Please login to access your account.')) {
        setState(() {
          _selectedIndex = index;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var selectedColor = ColorResources.appColorOrage;

    return Scaffold(
      body: _screens[_selectedIndex],

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (AuthHelper.requireLogin(context, message: 'Please login to pay bills.')) {
            Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantListScreen()));
          }
        },
        backgroundColor: Colors.transparent,
        elevation: 6,
        shape: const CircleBorder(),
        child: Ink(
          decoration: BoxDecoration(color: ColorResources.appColor, shape: BoxShape.circle),
          child: Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long, color: Colors.white, size: 20),
                const SizedBox(height: 2),
                Text(
                  "Pay Bill",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _selectedIndex,
        onTap: (index) {
          _onItemTapped(index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: selectedColor,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(Images.home, height: 22, color: _selectedIndex == 0 ? selectedColor : Colors.grey),
            label: "HOME",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt, size: 22, color: _selectedIndex == 1 ? selectedColor : Colors.grey),
            label: "ACTIVITY",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.circle, color: Colors.transparent),
            label: "",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.feedback, size: 22, color: _selectedIndex == 3 ? selectedColor : Colors.grey),
            label: "FEEDBACK",
          ),
          BottomNavigationBarItem(
            icon: Image.asset(Images.user, height: 22, color: _selectedIndex == 4 ? selectedColor : Colors.grey),
            label: "ACCOUNT",
          ),
        ],
      ),
    );
  }
}

class ComingSoonScreen extends StatelessWidget {
  final String title;
  final bool showAppBar;

  const ComingSoonScreen({super.key, required this.title, this.showAppBar = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: showAppBar
          ? AppBar(
              title: Text(
                title,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 0,
            )
          : null,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: ColorResources.appColorOrage,
            ),
            const SizedBox(height: 24),
            Text(
              "Coming Soon",
              style: GoogleFonts.poppins(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "$title features are under development",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Stay tuned for exciting updates!",
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
