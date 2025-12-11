import 'package:app/helper/custom_loder.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/user_provider.dart';
import 'package:app/ui/custom_widgets/log_out_dialog.dart';
import 'package:app/ui/custom_widgets/delete_account_dialog.dart';
import 'package:app/ui/screens/account/edit_profile_page.dart';
import 'package:app/ui/screens/feedback/ticket_list_screen.dart';
import 'package:app/ui/screens/paybill/paybill_screen.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:app/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/ui/screens/feedback/feedback_list_screen.dart';
import 'package:url_launcher/url_launcher.dart';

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
                  // App Logo
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Image.asset(
                            Images.mascot,
                            height: 80,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Flexible(
                          child: Image.asset(
                            Images.appLogoCropped,
                            height: 80,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ),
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
                  // My Activity Card
                  _buildMenuCard([
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.list_alt, color: ColorResources.appColorOrage),
                      "My Activity",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => PayBillScreen(isOnlyPaid: true)));
                      },
                    ),
                  ]),

                  const SizedBox(height: 20),
                  // Feedback Card
                  _buildMenuCard([
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.feedback, color: ColorResources.appColorOrage),
                      "Feedback",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const FeedbackListScreen()));
                      },
                    ),
                  ]),

                  const SizedBox(height: 20),
                  // Menu Options - Second Card
                  _buildMenuCard([
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.support, color: ColorResources.appColorOrage),
                      "Tickets",
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const TicketListScreen()));
                      },
                    ),
                    // Commented out - Coming Soon screens
                    // AccountScreen._buildMenuItem(
                    //   const Icon(Icons.group_add, color: ColorResources.appColorOrage),
                    //   "Refer & Earn",
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => const ComingSoonScreen(title: "Refer & Earn", showAppBar: true)),
                    //     );
                    //   },
                    // ),
                    // AccountScreen._buildMenuItem(
                    //   const Icon(Icons.card_giftcard, color: ColorResources.appColorOrage),
                    //   "Gift & Rewards",
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => const ComingSoonScreen(title: "Gift & Rewards", showAppBar: true)),
                    //     );
                    //   },
                    // ),
                    // AccountScreen._buildMenuItem(
                    //   const Icon(Icons.favorite_border, color: ColorResources.appColorOrage),
                    //   "Favorites",
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => const ComingSoonScreen(title: "Favorites", showAppBar: true)),
                    //     );
                    //   },
                    // ),
                    // AccountScreen._buildMenuItem(
                    //   const Icon(Icons.payment, color: ColorResources.appColorOrage),
                    //   "Manage Payment Options",
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => const ComingSoonScreen(title: "Manage Payment Options", showAppBar: true)),
                    //     );
                    //   },
                    // ),
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.privacy_tip, color: ColorResources.appColorOrage),
                      "Privacy Policy",
                      onTap: () {
                        _launchURL("https://grubgain.com/privacy-policy");
                      },
                    ),
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.description, color: ColorResources.appColorOrage),
                      "Terms & Conditions",
                      onTap: () {
                        _launchURL("https://grubgain.com/customer/terms-conditions");
                      },
                    ),
                    // AccountScreen._buildMenuItem(
                    //   const Icon(Icons.people_alt, color: ColorResources.appColorOrage),
                    //   "Partner Program",
                    //   onTap: () {
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(builder: (context) => const ComingSoonScreen(title: "Partner Program", showAppBar: true)),
                    //     );
                    //   },
                    // ),
                    AccountScreen._buildMenuItem(
                      const Icon(Icons.delete_forever, color: Colors.red),
                      "Delete Account",
                      onTap: () async {
                        showDeleteAccountDialog(context, () async {
                          final userProvider = Provider.of<UserProvider>(context, listen: false);
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          
                          // Show loading
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(child: CircularProgressIndicator()),
                          );
                          
                          final response = await userProvider.deleteUser(context);
                          
                          // Hide loading
                          if (context.mounted) Navigator.pop(context);
                          
                          if (response?.status == AppConstants.success200) {
                            // Show success message
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Account deleted successfully"),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              // Log out user after deletion
                              authProvider.logOutCustomer(context);
                            }
                          } else {
                            // Show error message
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(response?.message ?? "Failed to delete account"),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        });
                      },
                    ),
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

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Could not open the URL")),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }
}
