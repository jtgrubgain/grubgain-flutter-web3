import 'package:app/provider/auth_provider.dart';
import 'package:app/ui/screens/auth/login_page.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  navigate() async {
    var authProvider = Provider.of<AuthProvider>(context, listen: false);

    await Future.delayed(Duration(seconds: 1), () {
      if (authProvider.getCustomerId() != null && authProvider.getToken() != null) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Dashboard()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
      }
    });
  }

  @override
  void initState() {
    navigate();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorResources.appBgColor,
      body: Center(child: Image.asset(Images.splashImage)),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            height: 50,
            width: 50,
            child: Center(
              child: CircularProgressIndicator(backgroundColor: ColorResources.appColorOrage, color: ColorResources.appColorDeepGrey, strokeWidth: 4),
            ),
          ),
        ),
      ),
    );
  }
}
