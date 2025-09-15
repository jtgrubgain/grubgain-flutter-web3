import 'package:app/ui/screens/account/edit_profile_page.dart';
import 'package:app/ui/screens/paybill/paybill_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Card
              GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfilePage(emailAddress: "praveenshwh@huh,che")));
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ColorResources.appColorOrage, width: 1),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 3))],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: ColorResources.appColorOrage.withOpacity(.3),
                        child: const Text(
                          "A",
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Amit Tambe",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                            SizedBox(height: 4),
                            Text("+919820450671", style: TextStyle(fontSize: 14, color: Colors.black54)),
                          ],
                        ),
                      ),
                      const Icon(Icons.edit, color: ColorResources.appColorOrage),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              // Menu Options
              _buildMenuCard([
                _buildMenuItem(
                  const Icon(Icons.list_alt, color: ColorResources.appColorOrage),
                  "Your Activity",
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => PayBillScreen()));
                  },
                ),
                _buildMenuItem(const Icon(Icons.workspace_premium, color: ColorResources.appColorOrage), "Prime Membership"),
                _buildMenuItem(
                  ImageIcon(AssetImage(Images.sponsor), color: ColorResources.appColorOrage, size: 22),
                  "Be a Investor",
                  trailing: const Text(
                    "Apply Now",
                    style: TextStyle(color: ColorResources.appColorOrage, fontWeight: FontWeight.bold),
                  ),
                ),
              ]),

              const SizedBox(height: 20),
              _buildMenuCard([
                _buildMenuItem(const Icon(Icons.group_add, color: ColorResources.appColorOrage), "Refer & Earn"),
                _buildMenuItem(const Icon(Icons.card_giftcard, color: ColorResources.appColorOrage), "Gift & Rewards"),
                _buildMenuItem(const Icon(Icons.favorite_border, color: ColorResources.appColorOrage), "Favorites"),
                _buildMenuItem(const Icon(Icons.payment, color: ColorResources.appColorOrage), "Manage Payment Options"),
                _buildMenuItem(const Icon(Icons.privacy_tip, color: ColorResources.appColorOrage), "Privacy Policy / T&C"),
                _buildMenuItem(const Icon(Icons.people_alt, color: ColorResources.appColorOrage), "Partner Program"),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  // Card with list of items
  Widget _buildMenuCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 3))],
      ),
      child: Column(children: children),
    );
  }

  // Single menu item
  static Widget _buildMenuItem(Widget leading, String title, {Widget? trailing, Function()? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: leading,
      title: Text(
        title,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black),
      ),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black45),
    );
  }
}
