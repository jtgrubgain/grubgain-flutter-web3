import 'package:app/helper/custom_loder.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/user_provider.dart';
import 'package:app/ui/custom_widgets/log_out_dialog.dart';
import 'package:app/ui/screens/account/edit_profile_page.dart';
import 'package:app/ui/screens/paybill/paybill_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();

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

class _AccountScreenState extends State<AccountScreen> {
  fetchProfile() async {
    await Provider.of<UserProvider>(context, listen: false).customerProfile(context);
  }

  @override
  void initState() {
    fetchProfile();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Consumer<UserProvider>(
        builder: (context, details, child) {
          if (details.customerModel == null) {
            return SpinKitRing(color: ColorResources.appColorBlue);
          }
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Card
                  GestureDetector(
                    onTap: () {
                      if (details.customerModel?.details?.email != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => EditProfilePage(emailAddress: details.customerModel!.details!.email!)),
                        );
                      }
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
                            child: Text(
                              (details.customerModel?.details?.customerName?.isNotEmpty ?? false)
                                  ? details.customerModel!.details!.customerName![0].toUpperCase()
                                  : "?",
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                            ),
                          ),

                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  details.customerModel?.details?.customerName ?? '',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                                SizedBox(height: 4),
                                Text(details.customerModel?.details?.email ?? "", style: TextStyle(fontSize: 14, color: Colors.black54)),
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
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.list_alt, color: ColorResources.appColorOrage),
                      "Your Activity",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => PayBillScreen()));
                      },
                    ),
                    AccountScreen._buildMenuItem(const Icon(Icons.workspace_premium, color: ColorResources.appColorOrage), "Prime Membership"),
                    AccountScreen._buildMenuItem(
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
                    AccountScreen._buildMenuItem(const Icon(Icons.group_add, color: ColorResources.appColorOrage), "Refer & Earn"),
                    AccountScreen._buildMenuItem(const Icon(Icons.card_giftcard, color: ColorResources.appColorOrage), "Gift & Rewards"),
                    AccountScreen._buildMenuItem(const Icon(Icons.favorite_border, color: ColorResources.appColorOrage), "Favorites"),
                    AccountScreen._buildMenuItem(const Icon(Icons.payment, color: ColorResources.appColorOrage), "Manage Payment Options"),
                    AccountScreen._buildMenuItem(const Icon(Icons.privacy_tip, color: ColorResources.appColorOrage), "Privacy Policy / T&C"),
                    AccountScreen._buildMenuItem(const Icon(Icons.people_alt, color: ColorResources.appColorOrage), "Partner Program"),
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.logout_rounded, color: ColorResources.appColorOrage),
                      "Log Out",
                      onTap: () async {
                        showLogoutDialog(context, () async {
                          Provider.of<AuthProvider>(context, listen: false).logOutCustomer(context);
                        });
                      },
                    ),
                  ]),
                ],
              ),
            ),
          );
        },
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
}
