import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/booking.dart';
import '../providers/booking_provider.dart';
import '../theme/app_colors.dart';

class EditBookingPage extends StatefulWidget {
  final Booking booking;
  const EditBookingPage({super.key, required this.booking});

  @override
  State<EditBookingPage> createState() => _EditBookingPageState();
}

class _EditBookingPageState extends State<EditBookingPage> {
  late DateTime selectedDate;
  late TimeOfDay startTime;
  late TimeOfDay endTime;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.booking.bookingDate;
    startTime = _parseTime(widget.booking.startTime);
    endTime = _parseTime(widget.booking.endTime);
  }

  TimeOfDay _parseTime(String time) {
    // Standardizing time parsing
    final parts = time.split(":");
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String _formatTime(TimeOfDay time) {
    return time.format(context);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: startTime,
    );
    if (picked != null) setState(() => startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: endTime,
    );
    if (picked != null) setState(() => endTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Edit Booking"),
        centerTitle: true,
        backgroundColor: AppColors.primaryDark,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.booking.hallName,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              "Update your booking details below",
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            _cardTile(
              icon: Icons.calendar_month,
              title: "Booking Date",
              value: DateFormat('dd MMM yyyy').format(selectedDate),
              onTap: _pickDate,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _cardTile(
                    icon: Icons.schedule,
                    title: "Start Time",
                    value: _formatTime(startTime),
                    onTap: _pickStartTime,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _cardTile(
                    icon: Icons.schedule,
                    title: "End Time",
                    value: _formatTime(endTime),
                    onTap: _pickEndTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            /// --- UPDATED SAVE BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () async {
                  // 1. Show loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                    const Center(child: CircularProgressIndicator(
                        color: AppColors.accentGold)),
                  );

                  // 2. Format the updated data
                  final updated = widget.booking.copyWith(
                    bookingDate: selectedDate,
                    startTime: "${startTime.hour}:${startTime.minute.toString()
                        .padLeft(2, '0')}",
                    endTime: "${endTime.hour}:${endTime.minute.toString()
                        .padLeft(2, '0')}",
                  );

                  // 3. Call Provider (which hits PHP backend)
                  await context.read<BookingProvider>().updateBooking(updated);

                  // 4. Close loading and go back
                  if (mounted) {
                    Navigator.pop(context); // Close loading
                    Navigator.pop(context); // Exit Edit Page

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Booking updated in database!")),
                    );
                  }
                },
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// --- CANCEL BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () => _confirmCancel(context),
                child: const Text(
                  "Cancel Booking",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardTile({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.accentGold),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// --- UPDATED CANCEL DIALOG ---
  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) =>
          AlertDialog(
            title: const Text("Cancel Booking?"),
            content: const Text("This action cannot be undone. Are you sure?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("No"),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(ctx); // Close the confirmation dialog

                  // 1. Show a loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                    const Center(
                        child: CircularProgressIndicator(color: Colors.red)),
                  );

                  // 2. Call the provider to update MySQL
                  await context.read<BookingProvider>().cancelBookingById(
                      widget.booking.id);

                  if (mounted) {
                    Navigator.pop(context); // Close loading indicator
                    Navigator.pop(context); // Go back to My Bookings list

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Booking has been cancelled."),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text(
                    "Yes, Cancel", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
  }
}