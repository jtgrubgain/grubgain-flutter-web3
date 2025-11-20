import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class CommunityWidget extends StatelessWidget {
  const CommunityWidget({super.key});

  // Replace with your actual links
  final String instagramUrl = "https://www.instagram.com/grubgain/";
  final String facebookUrl =
      "https://www.facebook.com/profile.php?id=61577157061593";
  final String whatsappUrl = "https://wa.me/917304702620";
  final String twitter = "https://x.com/GrubGain";
  final String youtube = "https://www.youtube.com/@GrubGain";
  final String linkedin = "https://www.linkedin.com/in/grub-gain-9225a736b/";

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Could not launch $url");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: AssetImage(Images.grubgain_app_logo),
                  backgroundColor: Colors.grey.shade100,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Join Our Community",
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
              
                      Text(
                        "Stay connected with us on social platforms and never miss an update!",
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: Colors.black54,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),
            // All 6 icons in one row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSocialButton(
                    imagePath: Images.instagram,
                    onTap: () => _launchUrl(instagramUrl),
                  ),
                  const SizedBox(width: 16),
                  _buildSocialButton(
                    imagePath: Images.facebook,
                    onTap: () => _launchUrl(facebookUrl),
                  ),
                  const SizedBox(width: 16),
                  _buildSocialButton(
                    imagePath: Images.whatsapp,
                    onTap: () => _launchUrl(whatsappUrl),
                  ),
                  const SizedBox(width: 16),
                  _buildSocialButton(
                    imagePath: Images.twitter,
                    onTap: () => _launchUrl(twitter),
                  ),
                  const SizedBox(width: 16),
                  _buildSocialButton(
                    imagePath: Images.youtube,
                    onTap: () => _launchUrl(youtube),
                  ),
                  const SizedBox(width: 16),
                  _buildSocialButton(
                    imagePath: Images.linkedin,
                    onTap: () => _launchUrl(linkedin),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Image.asset(imagePath, height: 28),
        ),
      ),
    );
  }
}
