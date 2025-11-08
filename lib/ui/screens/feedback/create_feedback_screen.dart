import 'package:app/helper/custom_loder.dart';
import 'package:app/helper/show_toast.dart';
import 'package:app/provider/account_provider.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class CreateFeedbackScreen extends StatefulWidget {
  const CreateFeedbackScreen({
    super.key,
    required this.orderId,
    required this.restaurantId,
    required this.restaurantName,
  });

  final String orderId;
  final int restaurantId;
  final String restaurantName;

  @override
  State<CreateFeedbackScreen> createState() => _CreateFeedbackScreenState();
}

class _CreateFeedbackScreenState extends State<CreateFeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  int _selectedRating = 0;

  @override
  void dispose() {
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
          "Submit Feedback",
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
                // Order Information (Read-only)
                Text(
                  "Order Information",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: widget.orderId,
                  readOnly: true,
                  decoration: _inputDecoration("Order ID"),
                ),
                const SizedBox(height: 24),

                // Restaurant Name (Read-only)
                Text(
                  "Restaurant",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: widget.restaurantName,
                  readOnly: true,
                  decoration: _inputDecoration("Restaurant Name"),
                ),
                const SizedBox(height: 24),

                // Rating
                Text(
                  "Rating",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedRating = index + 1;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          index < _selectedRating ? Icons.star : Icons.star_border,
                          color: ColorResources.appColorOrage,
                          size: 40,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),

                // Comment
                Text(
                  "Comment",
                  style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _commentController,
                  maxLines: 5,
                  decoration: _inputDecoration("Write your feedback here..."),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter your feedback";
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
                    onPressed: _submitFeedback,
                    child: Text(
                      "SUBMIT FEEDBACK",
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

  void _submitFeedback() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select a rating", style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    CustomLoader.show(context);
    final response = await Provider.of<AccountProvider>(context, listen: false).submitFeedback(
      context: context,
      restaurantId: widget.restaurantId.toString(),
      restaurant: widget.restaurantName,
      rating: _selectedRating,
      comment: _commentController.text.trim(),
      orderId: widget.orderId,
    );
    CustomLoader.hide(context);

    if (response?.status == AppConstants.success200) {
      showErrorSnackBar(context, response?.message, isError: false);
      Navigator.pop(context, true); // Return true to indicate feedback was submitted
    } else {
      showErrorSnackBar(context, response?.message ?? "Failed to submit feedback", isError: true);
    }
  }
}
