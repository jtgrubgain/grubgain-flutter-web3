import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/helper/sized_box.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/ui/screens/location_picker/location_picker.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key, required this.emailAddress});
  final String emailAddress;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final mobileController = TextEditingController();
  final addressLine1Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final referralController = TextEditingController();

  final firstNameFocus = FocusNode();
  final lastNameFocus = FocusNode();
  final mobileFocus = FocusNode();
  final addressLine1Focus = FocusNode();
  final cityFocus = FocusNode();
  final stateFocus = FocusNode();
  final referralFocus = FocusNode();

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    mobileController.dispose();
    addressLine1Controller.dispose();
    cityController.dispose();
    stateController.dispose();
    referralController.dispose();

    firstNameFocus.dispose();
    lastNameFocus.dispose();
    mobileFocus.dispose();
    addressLine1Focus.dispose();
    cityFocus.dispose();
    stateFocus.dispose();
    referralFocus.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,

      labelStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      prefix: label == "Mobile Number" ? Text("+91 ") : null,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ColorResources.appColorOrage),
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
    );
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const LocationPickerPage()));

    if (result != null && result is Map) {
      setState(() {
        addressLine1Controller.text = result["address"] ?? "";
        cityController.text = result["city"] ?? "";
        stateController.text = result["state"] ?? "";
      });

      debugPrint("Picked Lat: ${result["lat"]}, Lng: ${result["lng"]}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              /// Logo
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: Image.asset(Images.appLogoCropped, height: 80),
                ),
              ),
              const SizedBox(height: 20),

              /// Email + Change
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("🇮🇳  ", style: TextStyle(fontSize: 20)),
                  Flexible(
                    child: Text(
                      widget.emailAddress,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "CHANGE",
                      style: GoogleFonts.poppins(color: ColorResources.appColorBlue, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              /// Name fields
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: firstNameController,
                      focusNode: firstNameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => FocusScope.of(context).requestFocus(lastNameFocus),
                      decoration: _inputDecoration("First Name"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lastNameController,
                      focusNode: lastNameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => FocusScope.of(context).requestFocus(mobileFocus),
                      decoration: _inputDecoration("Last Name"),

                      textCapitalization: TextCapitalization.words,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              /// Mobile Number
              TextField(
                controller: mobileController,
                focusNode: mobileFocus,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                textCapitalization: TextCapitalization.words,
                buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(addressLine1Focus),
                decoration: _inputDecoration("Mobile Number"),
              ),
              const SizedBox(height: 16),

              /// Address Line 1
              TextField(
                controller: addressLine1Controller,
                focusNode: addressLine1Focus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(cityFocus),
                decoration: _inputDecoration("Address Line 1"),
              ),
              const SizedBox(height: 16),

              /// City
              TextField(
                controller: cityController,
                focusNode: cityFocus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(stateFocus),
                decoration: _inputDecoration("City"),
              ),
              const SizedBox(height: 16),

              /// State
              TextField(
                controller: stateController,
                focusNode: stateFocus,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(referralFocus),
                decoration: _inputDecoration("State"),
              ),
              const SizedBox(height: 16),

              /// Country
              TextField(
                readOnly: true,
                controller: TextEditingController(text: "India"),
                decoration: _inputDecoration("Country"),
                textCapitalization: TextCapitalization.words,
              ),

              // 10.heightBox,
              // TextButton.icon(
              //   onPressed: _pickLocation,
              //   icon: const Icon(Icons.location_on, color: Colors.red),
              //   label: const Text("Pick from Map"),
              // ),
              // const SizedBox(height: 16),

              // /// Referral Code
              // TextField(
              //   controller: referralController,
              //   focusNode: referralFocus,
              //   textInputAction: TextInputAction.done,
              //   onSubmitted: (_) {
              //     FocusScope.of(context).unfocus();
              //     _onRegister();
              //   },
              //   decoration: _inputDecoration("Referral Code (Optional)"),
              // ),

              // Bottom confirm button
              const SizedBox(height: 30),

              /// Register Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorResources.appColorBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  onPressed: _onRegister,
                  child: Text(
                    "REGISTER",
                    style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onRegister() async {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final mobile = mobileController.text.trim();
    final address = addressLine1Controller.text.trim();
    final city = cityController.text.trim();
    final state = stateController.text.trim();
    final referral = referralController.text.trim();

    if (firstName.isEmpty) {
      showErrorSnackBar(context, "Please enter your first name");
      return;
    }
    if (lastName.isEmpty) {
      showErrorSnackBar(context, "Please enter your last name");
      return;
    }
    if (mobile.isEmpty || mobile.length != 10 || !RegExp(r'^[0-9]+$').hasMatch(mobile)) {
      showErrorSnackBar(context, "Please enter a valid 10-digit mobile number");
      return;
    }
    if (address.isEmpty) {
      showErrorSnackBar(context, "Please enter your address");
      return;
    }
    if (city.isEmpty) {
      showErrorSnackBar(context, "Please enter your city");
      return;
    }
    if (state.isEmpty) {
      showErrorSnackBar(context, "Please enter your state");
      return;
    }

    Map<String, dynamic> data = {
      "customer_name": "$firstName $lastName",
      "email": widget.emailAddress,
      "mobile": mobile,
      "address": address,
      "city": city,
      "state": state,
      "country": "India",
      "referral_code": referral.isNotEmpty ? referral : null,
    };

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    try {
      CustomLoader.show(context);
      final response = await authProvider.registerCustomer(data);
      CustomLoader.hide(context);

      if (response?.status == AppConstants.success200) {
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const Dashboard()), (route) => false);
      }

      showErrorSnackBar(context, response?.message ?? "Something went wrong", isError: response?.status != AppConstants.success200);
    } catch (e) {
      showErrorSnackBar(context, "Failed to register: $e", isError: true);
    }
  }
}
