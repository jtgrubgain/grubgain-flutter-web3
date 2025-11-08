import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/provider/account_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateTicketScreen extends StatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _commentController = TextEditingController();

  @override
  void dispose() {
    _subjectController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.black54),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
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
        title: Text(
          "Create Support Ticket",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Subject
                Text(
                  "Subject",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _subjectController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration("Enter ticket subject"),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter a subject";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Comment/Query
                Text(
                  "Description",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _commentController,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: _inputDecoration("Describe your issue or query..."),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please describe your issue";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorResources.appColorOrage,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 0,
                    ),
                    onPressed: _submitTicket,
                    child: Text(
                      "CREATE TICKET",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitTicket() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    CustomLoader.show(context);
    final response = await Provider.of<AccountProvider>(context, listen: false).createTicket(
      context: context,
      subject: _subjectController.text.trim(),
      comment: _commentController.text.trim(),
    );
    CustomLoader.hide(context);

    if (response?.status == AppConstants.success200) {
      showErrorSnackBar(context, response?.message, isError: false);
      Navigator.pop(context);
    } else {
      showErrorSnackBar(context, response?.message ?? "Failed to create ticket", isError: true);
    }
  }
}