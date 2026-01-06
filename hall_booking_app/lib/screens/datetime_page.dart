import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/hall.dart';
import '../theme/app_colors.dart';
import 'addons_page.dart';
import '../providers/hall_provider.dart';

class SelectDateTimePage extends StatefulWidget {
  final Hall hall;    //pass the hall

  const SelectDateTimePage({
  super.key,
  required this.hall,
  });

  @override
  State<SelectDateTimePage> createState() => _SelectDateTimePageState();
}

class _SelectDateTimePageState extends State<SelectDateTimePage> {
  DateTime? selectedDate;
  String? startTime;
  String? endTime;

  final times = ["8:00", "10:00", "12:00", "14:00", "16:00", "18:00"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "EliteSpace",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: const [
                  Icon(Icons.event, color: AppColors.accentGold, size: 32),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Book your preferred date and time for the venue",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // SECTION TITLE
            const Text(
              "Select Date",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              "Choose when you'd like to book this venue",
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),

            // CALENDAR CARD
            _card(
              child: GestureDetector(
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: now,
                    lastDate: DateTime(now.year + 2),
                    initialDate: now,
                  );
                  if (picked != null) setState(() => selectedDate = picked);
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calendar_month,
                        color: AppColors.accentGold, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      selectedDate == null
                          ? "Tap to select date"
                          : DateFormat.yMMMMEEEEd().format(selectedDate!),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: selectedDate != null
                            ? AppColors.accentGold
                            : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // TIME SELECTION
            const Text(
              "Select Time",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Icon(Icons.access_time, color: AppColors.accentGold),
                const SizedBox(width: 12),
                Expanded(
                  child: _dropdown(
                      "Start Time", startTime, (v) => setState(() => startTime = v)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child:
                  _dropdown("End Time", endTime, (v) => setState(() => endTime = v)),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // NEXT BUTTON
            _primaryButton("Next: Add Services", () {
              if (selectedDate != null && startTime != null && endTime != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddOnServicesPage(
                      hall: widget.hall,
                      selectedDate: selectedDate!,
                      startTime: startTime!,
                      endTime: endTime!,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please select date, start time, and end time"),
                  ),
                );
              }
            }),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    height: 160,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  Widget _dropdown(String label, String? value, Function(String?) onChanged) =>
      DropdownButtonFormField(
        value: value,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        hint: Text(label),
        items: times
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
      );

  Widget _primaryButton(String text, VoidCallback onTap) => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentGold,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      onPressed: onTap,
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
  );
}