import 'package:app/ui/screens/dashboard/dashboard.dart';
import 'package:app/utils/color_constant.dart';
import 'package:app/utils/images.dart';
import 'package:flutter/material.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key, required this.emailAddress});
  final String emailAddress;

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController referralController = TextEditingController();

  /// Focus nodes
  final FocusNode firstNameFocus = FocusNode();
  final FocusNode lastNameFocus = FocusNode();
  final FocusNode mobileFocus = FocusNode();
  final FocusNode addressLine1Focus = FocusNode();
  final FocusNode cityFocus = FocusNode();
  final FocusNode stateFocus = FocusNode();
  final FocusNode referralFocus = FocusNode();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              /// Logo
              Center(child: Image.asset(Images.appLogoCropped)),

              /// Email + Flag
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("🇮🇳  ", style: TextStyle(fontSize: 20)),
                  Flexible(
                    child: Text(
                      widget.emailAddress,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      "CHANGE",
                      style: TextStyle(color: ColorResources.appColorBlue, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),

              /// Form fields
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: firstNameController,
                      focusNode: firstNameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => FocusScope.of(context).requestFocus(lastNameFocus),
                      decoration: const InputDecoration(labelText: "First name", border: UnderlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: lastNameController,
                      focusNode: lastNameFocus,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => FocusScope.of(context).requestFocus(mobileFocus),
                      decoration: const InputDecoration(labelText: "Last name", border: UnderlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextField(
                controller: mobileController,
                focusNode: mobileFocus,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                buildCounter: (context, {required currentLength, required isFocused, required maxLength}) => null,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(addressLine1Focus),
                decoration: const InputDecoration(labelText: "Mobile Number", border: UnderlineInputBorder()),
              ),
              const SizedBox(height: 16),

              /// Address Line 1
              TextField(
                controller: addressLine1Controller,
                focusNode: addressLine1Focus,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(cityFocus),
                decoration: const InputDecoration(labelText: "Address Line 1", border: UnderlineInputBorder()),
              ),
              const SizedBox(height: 16),

              /// City
              TextField(
                controller: cityController,
                focusNode: cityFocus,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(stateFocus),
                decoration: const InputDecoration(labelText: "City", border: UnderlineInputBorder()),
              ),
              const SizedBox(height: 16),

              /// State
              TextField(
                controller: stateController,
                focusNode: stateFocus,
                textInputAction: TextInputAction.next,
                onSubmitted: (_) => FocusScope.of(context).requestFocus(referralFocus),
                decoration: const InputDecoration(labelText: "State", border: UnderlineInputBorder()),
              ),
              const SizedBox(height: 16),

              /// Country (auto filled as India)
              TextField(
                readOnly: true,

                controller: TextEditingController(text: "India"),
                decoration: const InputDecoration(labelText: "Country", border: UnderlineInputBorder(), hintText: "India"),
              ),
              const SizedBox(height: 16),

              /// Referral Code
              TextField(
                controller: referralController,
                focusNode: referralFocus,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) {
                  FocusScope.of(context).unfocus();
                  _onRegister();
                },
                decoration: const InputDecoration(labelText: "Referral Code (optional)", border: UnderlineInputBorder()),
              ),
              const SizedBox(height: 30),

              /// Register button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorResources.appColorBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    elevation: 0,
                  ),
                  onPressed: _onRegister,
                  child: const Text(
                    "REGISTER",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onRegister() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => Dashboard()));
    print("Register clicked!");
    print("First: ${firstNameController.text}");
    print("Last: ${lastNameController.text}");
    print("Mobile: ${mobileController.text}");
    print("Address Line1: ${addressLine1Controller.text}");
    print("City: ${cityController.text}");
    print("State: ${stateController.text}");
    print("Country: India");
    print("Referral: ${referralController.text}");
  }
}
