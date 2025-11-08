import 'package:app/models/feedback_list_model.dart';
import 'package:app/provider/account_provider.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class FeedbackListScreen extends StatefulWidget {
  const FeedbackListScreen({super.key});

  @override
  State<FeedbackListScreen> createState() => _FeedbackListScreenState();
}

class _FeedbackListScreenState extends State<FeedbackListScreen> {
  @override
  void initState() {
    super.initState();
    fetchFeedbackList();
  }

  fetchFeedbackList() async {
    await Provider.of<AccountProvider>(context, listen: false).fetchFeedbackList(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Feedback",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        elevation: 0,
        backgroundColor: ColorResources.appColorOrage,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AccountProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(child: CircularProgressIndicator(color: ColorResources.appColorBlue));
          }

          final feedbackList = provider.feedbackListModel?.lists ?? [];

          if (feedbackList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.feedback_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    "No feedback yet",
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Feedback can be submitted from order details",
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await fetchFeedbackList();
            },
            color: ColorResources.appColorOrage,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: feedbackList.length,
              itemBuilder: (context, index) {
                final feedback = feedbackList[index];
                return _buildFeedbackCard(feedback);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeedbackCard(ListElement feedback) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    feedback.restaurant ?? "Restaurant",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                _buildRatingStars(feedback.rating ?? 0),
              ],
            ),
            if (feedback.orderId != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.receipt, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    "Order ID: ${feedback.orderId}",
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
            if (feedback.comment != null && feedback.comment!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                feedback.comment!,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (feedback.status != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: feedback.status!.toLowerCase() == 'active'
                          ? ColorResources.appColorGreen
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      feedback.status!,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: feedback.status!.toLowerCase() == 'active'
                            ? Colors.white
                            : Colors.black87,
                      ),
                    ),
                  ),
                const Spacer(),
                if (feedback.createdAt != null)
                  Text(
                    DateFormat('MMM dd, yyyy').format(feedback.createdAt!),
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingStars(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: ColorResources.appColorOrage,
          size: 18,
        );
      }),
    );
  }
}
