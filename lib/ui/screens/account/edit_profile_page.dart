import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.emailAddress});

  final String emailAddress;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final firstNameController = TextEditingController(text: "John");
  final lastNameController = TextEditingController(text: "Doe");
  final mobileController = TextEditingController(text: "9876543210");
  final addressLine1Controller = TextEditingController(text: "123 Street");
  final cityController = TextEditingController(text: "Mumbai");
  final stateController = TextEditingController(text: "Maharashtra");
  final referralController = TextEditingController(text: "ABC123");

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

              /// State
              TextField(
                controller: stateController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _inputDecoration("State"),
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

  void _onUpdateProfile() {
    print("Profile Updated!");
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Dashboard()));
  }
}
