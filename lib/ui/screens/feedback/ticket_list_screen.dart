import 'package:app/helper/custom_loder.dart';
import 'package:app/models/ticket_list_model.dart';
import 'package:app/provider/account_provider.dart';
import 'package:app/ui/screens/feedback/create_ticket_screen.dart';
import 'package:app/utils/app_constants.dart';
import 'package:app/utils/color_constant.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  @override
  void initState() {
    super.initState();
    fetchTicketList();
  }

  fetchTicketList() async {
    await Provider.of<AccountProvider>(context, listen: false).fetchTicketList(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(
          "Support Tickets",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        elevation: 0,
        backgroundColor: ColorResources.appColorOrage,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateTicketScreen()),
              ).then((_) => fetchTicketList());
            },
          ),
        ],
      ),
      body: Consumer<AccountProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return Center(child: SpinKitRing(color: ColorResources.appColorBlue));
          }

          final ticketList = provider.ticketListModel?.lists ?? [];

          if (ticketList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.support_agent_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    "No tickets yet",
                    style: GoogleFonts.poppins(fontSize: 16, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Create a support ticket for assistance",
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CreateTicketScreen()),
                      ).then((_) => fetchTicketList());
                    },
                    icon: const Icon(Icons.add),
                    label: Text("Create Ticket", style: GoogleFonts.poppins()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorResources.appColorOrage,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await fetchTicketList();
            },
            color: ColorResources.appColorOrage,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: ticketList.length,
              itemBuilder: (context, index) {
                final ticket = ticketList[index];
                return _buildTicketCard(ticket);
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateTicketScreen()),
          ).then((_) => fetchTicketList());
        },
        backgroundColor: ColorResources.appColorOrage,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTicketCard(TicketElement ticket) {
    final isResolved = ticket.status == "1";
    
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.subject ?? "No Subject",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      if (ticket.ticketId != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.confirmation_number, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              ticket.ticketId!,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: ColorResources.appColorBlue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isResolved ? ColorResources.appColorGreen : Colors.orange[100],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    isResolved ? "Resolved" : "Open",
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isResolved ? Colors.white : Colors.orange[900],
                    ),
                  ),
                ),
              ],
            ),
            if (ticket.query != null && ticket.query!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Text(
                  ticket.query!,
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.black87),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                if (ticket.createdAt != null)
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('MMM dd, yyyy').format(ticket.createdAt!),
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                const Spacer(),
                if (ticket.updatedAt != null && ticket.updatedAt != ticket.createdAt)
                  Row(
                    children: [
                      Icon(Icons.update, size: 12, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        "Updated ${DateFormat('MMM dd').format(ticket.updatedAt!)}",
                        style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
