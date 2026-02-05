import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/provider/auth_provider.dart' as app_auth;
import 'package:app/ui/screens/auth/verify_otp_page.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  bool isEmailValid = false;

  final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

  @override
  void initState() {
    super.initState();
    emailController.addListener(_validateEmail);
  }

  void _validateEmail() {
    final text = emailController.text.trim();
    setState(() {
      isEmailValid = emailRegex.hasMatch(text);
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final textScale = MediaQuery.textScaleFactorOf(context);

    return Scaffold(
      backgroundColor: ColorResources.appBgColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Stack(
                    children: [
                      /// Top Section: Logo & Mascot
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height * 0.67,
                        child: Column(
                          children: [
                            const SizedBox(height: 20),

                            /// Responsive Logo
                            Flexible(
                              flex: 2,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: size.height * 0.25,
                                    minHeight: 80,
                                  ),
                                  child: Image.asset(
                                    Images.appLogoCropped,
                                    fit: BoxFit.contain,
                                    scale: 4,
                                  ),
                                ),
                              ),
                            ),

                            /// Responsive Mascot
                            Flexible(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 40),
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: size.height * 0.25,
                                      minHeight: 150,
                                    ),
                                    child: Image.asset(
                                      Images.mascot,
                                      fit: BoxFit.contain,
                                      scale: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// Bottom Section: Card
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(24)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 10,
                                offset: Offset(0, -2),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              /// Welcome Text
                              Row(
                                children: [
                                  Text(
                                    "Welcome ",
                                    style: TextStyle(
                                      fontSize: 20 * textScale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text("👋",
                                      style: TextStyle(fontSize: 20 * textScale)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "With a valid email, you can get discounts and our other services",
                                style: TextStyle(
                                  fontSize: 14 * textScale,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 20),

                              /// Country selector + Email field
                              Row(
                                children: [
                                  Container(
                                    height: 48,
                                    width: 60,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.grey.shade400),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Center(
                                      child: Text("🇮🇳",
                                          style: TextStyle(fontSize: 22)),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: TextField(
                                      controller: emailController,
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: "Enter your email",
                                        filled: true,
                                        fillColor: Colors.white,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 16,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          borderSide: BorderSide(
                                            color: Colors.grey.shade400,
                                            width: 1,
                                          ),
                                        ),
                                        focusedBorder:
                                            const OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                              Radius.circular(10)),
                                          borderSide: BorderSide(
                                              color: Color(0xFFE97216),
                                              width: 2),
                                        ),
                                      ),
                                      keyboardType: TextInputType.emailAddress,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              /// Continue Button
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isEmailValid
                                        ? ColorResources.appColorBlue
                                        : Colors.grey.shade400,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: isEmailValid ? () => sendOtp() : null,
                                  child: Text(
                                    "Continue",
                                    style: TextStyle(
                                      fontSize: 16 * textScale,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              /// Divider with OR
                              Row(
                                children: [
                                  Expanded(
                                      child: Divider(color: Colors.grey.shade300)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Text(
                                      "OR",
                                      style: TextStyle(
                                        fontSize: 14 * textScale,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                      child: Divider(color: Colors.grey.shade300)),
                                ],
                              ),
                              const SizedBox(height: 16),

                              /// Google Sign-In Button
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                        color: Colors.grey.shade400, width: 1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    backgroundColor: Colors.white,
                                  ),
                                  onPressed: () async {
                                    await signInWithGoogle();
                                  },
                                  icon: Image.asset(Images.google,
                                      width: 24, height: 24),
                                  label: Text(
                                    "Continue with Google",
                                    style: TextStyle(
                                      fontSize: 16 * textScale,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> sendOtp() async {
    CustomLoader.show(context);

    try {
      final response =
          await Provider.of<app_auth.AuthProvider>(context, listen: false)
              .sendOtp(email: emailController.text);

      CustomLoader.hide(context);

      if (response?.status == AppConstants.success200) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtpPage(email: emailController.text),
          ),
        );
      }

      showErrorSnackBar(
        context,
        response?.message,
        isError: response?.status != AppConstants.success200,
      );
    } catch (e) {
      CustomLoader.hide(context);
      showErrorSnackBar(context, 'Error sending OTP: $e', isError: true);
    }
  }

  Future<void> signInWithGoogle() async {
    CustomLoader.show(context);

    try {
      String email = '';
      String displayName = '';
      String googleId = '';

      if (kIsWeb) {
        // ✅ Web: Firebase popup flow
        final provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});

        final userCred = await FirebaseAuth.instance
            .signInWithPopup(provider)
            .timeout(const Duration(seconds: 60));

        final user = userCred.user;
        if (user == null) {
          throw Exception('Google sign-in failed: user is null');
        }

        email = user.email ?? '';
        displayName = user.displayName ?? '';
        googleId = user.uid;
      } else {
        // ✅ Mobile: google_sign_in plugin
        final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
        await googleSignIn.signOut();

        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          CustomLoader.hide(context);
          return; // user cancelled
        }

        email = googleUser.email;
        displayName = googleUser.displayName ?? '';
        googleId = googleUser.id;
      }

      // Call backend API
      final authProvider =
          Provider.of<app_auth.AuthProvider>(context, listen: false);

      final response = await authProvider.googleSignIn(
        email: email,
        customerName: displayName,
        googleId: googleId,
      );

      CustomLoader.hide(context);

      if (response?.status == AppConstants.success200 && response?.token != null) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const Dashboard()),
          (route) => false,
        );

        showErrorSnackBar(
          context,
          response?.message ?? 'Login successful',
          isError: false,
        );
      } else {
        showErrorSnackBar(
          context,
          response?.message ?? 'Google sign-in failed',
          isError: true,
        );
      }
    } on FirebaseAuthException catch (e) {
      CustomLoader.hide(context);
      showErrorSnackBar(
        context,
        'Firebase Auth error: ${e.code} ${e.message ?? ''}',
        isError: true,
      );
    } catch (e) {
      CustomLoader.hide(context);
      showErrorSnackBar(context, 'Error signing in with Google: $e', isError: true);
    }
  }
}
