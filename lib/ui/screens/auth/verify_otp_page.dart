import 'dart:async';
import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/helper/sized_box.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/ui/screens/auth/registration_page.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

class VerifyOtpPage extends StatefulWidget {
  final String email; // email to show

  const VerifyOtpPage({super.key, required this.email});

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  late Timer _timer;
  int _start = 30; // 30 seconds countdown
  bool _canResend = false;

  String? otp;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    _start = 30;
    _canResend = false;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_start == 0) {
        setState(() {
          _canResend = true;
        });
        _timer.cancel();
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScaleFactorOf(context);

    final defaultPinTheme = PinTheme(
      width: 60,
      height: 60,
      textStyle: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.bold),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade700),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: Colors.orangeAccent),
        color: ColorResources.appBgColor,
      ),
    );

    return Scaffold(
      backgroundColor: ColorResources.appBgColor,
      appBar: AppBar(backgroundColor: ColorResources.appBgColor, elevation: 0, title: const Text("Verify OTP"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(Images.otpVerification, height: 100, color: ColorResources.appColor),
            30.heightBox,
            Text("Enter the 4-digit code sent to ${widget.email}", style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
            const SizedBox(height: 32),
            Center(
              child: Pinput(
                length: 4,
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
                showCursor: true,
                onCompleted: (pin) {
                  otp = pin;
                },
              ),
            ),
            20.heightBox,
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: _canResend
                      ? () {
                          resendOTP();
                        }
                      : null,
                  child: Text(
                    _canResend ? "Resend OTP" : "Resend OTP in $_start s",
                    style: TextStyle(color: _canResend ? Colors.black : Colors.grey.shade500, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  verifyOTP();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorResources.appColorBlue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: Text(
                  "Verify OTP",
                  style: TextStyle(fontSize: 16 * textScale, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  resendOTP() async {
    CustomLoader.show(context);
    await Provider.of<AuthProvider>(context, listen: false).sendOtp(email: widget.email).then((response) {
      CustomLoader.hide(context);
      if (response?.status == AppConstants.success200) {
        startTimer();
      }

      showErrorSnackBar(context, response?.message, isError: response?.status != AppConstants.success200);
    });
  }

  verifyOTP() async {
    if (otp == null || otp!.length < 4) {
      showErrorSnackBar(context, "Please enter 4 digit OPT.");
    } else {
      CustomLoader.show(context);
      await Provider.of<AuthProvider>(context, listen: false).verifyOTP(email: widget.email, otp: otp).then((response) {
        CustomLoader.hide(context);
        if (response?.status == AppConstants.success200) {
          if (response?.isExists == 1) {
            Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => Dashboard()), (route) => false);
          } else {
            Navigator.push(context, MaterialPageRoute(builder: (context) => RegistrationPage(emailAddress: widget.email)));
          }
        }

        showErrorSnackBar(context, response?.message, isError: response?.status != AppConstants.success200);
      });
    }
  }
}
