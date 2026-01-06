import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../models/booking.dart';

class BookingConfirmedPage extends StatefulWidget {
  final String hallId;
  final String hallName;
  final DateTime bookingDate;
  final String startTime;
  final String endTime;
  final double totalAmount;
  final List<int> selectedAddons;

  const BookingConfirmedPage({
    super.key,
    required this.hallId,
    required this.hallName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.totalAmount,
    required this.selectedAddons,
  });

  @override
  State<BookingConfirmedPage> createState() => _BookingConfirmedPageState();
}

class _BookingConfirmedPageState extends State<BookingConfirmedPage> {
  @override
  void initState() {
    super.initState();

    // ✅ This triggers the HTTP POST request to your PHP backend
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final bookingProvider = Provider.of<BookingProvider>(context, listen: false);

      await bookingProvider.addBooking(
        Booking(
          id: DateTime.now().millisecondsSinceEpoch.toString(), // MySQL will likely override this with AUTO_INCREMENT
          hallId: widget.hallId,
          hallName: widget.hallName,
          bookingDate: widget.bookingDate,
          startTime: widget.startTime,
          endTime: widget.endTime,
          totalAmount: widget.totalAmount,
          status: "upcoming",
        ),
        widget.selectedAddons,
      );
    });
  }

  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Cancel Booking?"),
          content: const Text(
            "Are you sure you want to cancel your reservation? This action cannot be undone.",
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Keep Booking", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                // Note: In a real app, you'd call bookingProvider.cancelBookingById(id) here
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Booking cancelled successfully."),
                    backgroundColor: Colors.redAccent,
                  ),
                );
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text("Yes, Cancel"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text("EliteSpace",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false, // Prevents user from going back to payment page
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Icon(Icons.check_circle_outline,
                      color: Colors.greenAccent.shade400, size: 80),
                  const SizedBox(height: 12),
                  const Text("Booking Confirmed!",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: 30),
            _buildDetailsCard(),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.red.shade300),
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () => _showCancelConfirmation(context),
                    child: const Text("Cancel Booking"),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    child: const Text("Back to Home"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)
        ],
      ),
      child: Column(
        children: [
          _detailRow("Hall", widget.hallName),
          _detailRow("Date", DateFormat("dd MMM yyyy").format(widget.bookingDate)),
          _detailRow("Time", "${widget.startTime} – ${widget.endTime}"),
          const Divider(height: 30),
          _detailRow("Total Paid", "RM ${widget.totalAmount.toStringAsFixed(2)}",
              isBold: true),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600)),
        ],
      ),
    );
  }
}