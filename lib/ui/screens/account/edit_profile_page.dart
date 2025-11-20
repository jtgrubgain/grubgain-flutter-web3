import 'dart:developer';

import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/provider/auth_provider.dart';
import 'package:app/provider/user_provider.dart';
import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.emailAddress});

  final String emailAddress;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final mobileController = TextEditingController();
  final addressLine1Controller = TextEditingController();
  final cityController = TextEditingController();
  final stateController = TextEditingController();
  final referralController = TextEditingController();

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: ColorResources.appColorOrage),
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
    );
  }

  @override
  void initState() {
    super.initState();

    autofillData();
  }

  void autofillData() {
    final customerDetails = Provider.of<UserProvider>(context, listen: false).customerModel?.details;

    log(customerDetails!.toJson().toString());

    if (customerDetails != null) {
      if (customerDetails.customerName != null && customerDetails.customerName!.isNotEmpty) {
        final names = customerDetails.customerName!.split(' ');
        if (names.isNotEmpty) firstNameController.text = names.first;
        if (names.length > 1) lastNameController.text = names.sublist(1).join(' ');
      }

      if (customerDetails.mobile != null) {
        mobileController.text = customerDetails.mobile.toString();
      }

      if (customerDetails.address != null) {
        addressLine1Controller.text = customerDetails.address!;
      }

      if (customerDetails.city != null) {
        cityController.text = customerDetails.city!;
      }

      if (customerDetails.state != null) {
        stateController.text = customerDetails.state!;
      }

      if (customerDetails.country != null) {
        // Optionally set country if you have a controller
        // countryController.text = customerDetails.country!;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Edit Profile", style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              /// Email (read-only)
              TextField(
                controller: TextEditingController(text: widget.emailAddress),
                readOnly: true,
                decoration: _inputDecoration("Email"),
              ),
              const SizedBox(height: 16),

              /// First + Last Name
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: firstNameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration("First Name"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lastNameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration("Last Name"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              /// Mobile Number
              TextField(
                controller: mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                buildCounter: (_, {required currentLength, required isFocused, required maxLength}) => null,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration("Mobile Number"),
              ),
              const SizedBox(height: 16),

              /// Address Line 1
              TextField(
                controller: addressLine1Controller,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration("Address Line 1"),
              ),
              const SizedBox(height: 16),

              /// City
              TextField(
                controller: cityController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration("City"),
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: stateController.text.isNotEmpty ? stateController.text : null,
                items: indianStates.map((state) {
                  return DropdownMenuItem(
                    value: state,
                    child: Text(state, style: GoogleFonts.poppins(fontSize: 14)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    stateController.text = value!;
                  });
                },
                decoration: _inputDecoration("State"),
                icon: const Icon(Icons.keyboard_arrow_down),
              ),
              const SizedBox(height: 16),

              /// Country
              TextField(
                readOnly: true,
                controller: TextEditingController(text: "India"),
                decoration: _inputDecoration("Country"),
              ),
              const SizedBox(height: 16),

              /// Referral Code
              TextField(
                controller: referralController,
                textInputAction: TextInputAction.done,
                decoration: _inputDecoration("Referral Code (Optional)"),
              ),
              const SizedBox(height: 30),

              /// Update Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorResources.appColorBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    elevation: 0,
                  ),
                  onPressed: _onUpdateProfile,
                  child: Text(
                    "UPDATE PROFILE",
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

  void _onUpdateProfile() async {
    // Basic validations
    String name = "${firstNameController.text.trim()} ${lastNameController.text.trim()}";
    String email = widget.emailAddress.trim();
    String mobile = mobileController.text.trim();
    String address = addressLine1Controller.text.trim();
    String city = cityController.text.trim();
    String state = stateController.text.trim();
    String country = "India";

    if (name.isEmpty || lastNameController.text.trim().isEmpty) {
      _showError("Please enter your name");
      return;
    }

    if (mobile.isEmpty || !RegExp(r'^[0-9]{10}$').hasMatch(mobile)) {
      _showError("Please enter a valid 10-digit mobile number");
      return;
    }

    if (address.isEmpty) {
      _showError("Please enter your address");
      return;
    }

    if (city.isEmpty) {
      _showError("Please enter your city");
      return;
    }

    if (state.isEmpty) {
      _showError("Please enter your state");
      return;
    }

    // Prepare data
    Map<String, String?> data = {
      "customer_name": name,
      "email": email,
      "mobile": mobile,
      "address": address,
      "city": city,
      "state": state,
      "country": country,
    };

    CustomLoader.show(context);
    await Provider.of<UserProvider>(context, listen: false).updateCustomerProfile(context, data).then((response) {
      CustomLoader.hide(context);

      showErrorSnackBar(context, response?.message, isError: response?.status != AppConstants.success200);

      if (response?.status == AppConstants.success200) {
        Navigator.pop(context);
      }
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  final List<String> indianStates = [
    "Andhra Pradesh",
    "Arunachal Pradesh",
    "Assam",
    "Bihar",
    "Chhattisgarh",
    "Goa",
    "Gujarat",
    "Haryana",
    "Himachal Pradesh",
    "Jharkhand",
    "Karnataka",
    "Kerala",
    "Madhya Pradesh",
    "Maharashtra",
    "Manipur",
    "Meghalaya",
    "Mizoram",
    "Nagaland",
    "Odisha",
    "Punjab",
    "Rajasthan",
    "Sikkim",
    "Tamil Nadu",
    "Telangana",
    "Tripura",
    "Uttar Pradesh",
    "Uttarakhand",
    "West Bengal",
    "Andaman and Nicobar Islands",
    "Chandigarh",
    "Dadra and Nagar Haveli and Daman & Diu",
    "Delhi",
    "Jammu and Kashmir",
    "Ladakh",
    "Lakshadweep",
    "Puducherry",
  ];
}
