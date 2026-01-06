import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/hall.dart';
import '../screens/payment_page.dart';
import '../theme/app_colors.dart';
import '../providers/booking_provider.dart';

class AddOnServicesPage extends StatefulWidget {
  final Hall hall;
  final DateTime selectedDate;
  final String startTime;
  final String endTime;

  const AddOnServicesPage({
    super.key,
    required this.hall,
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
  });

  @override
  State<AddOnServicesPage> createState() => _AddOnServicesPageState();
}

class _AddOnServicesPageState extends State<AddOnServicesPage> {
  // Store selected addon IDs instead of names to match database structure
  final Set<int> selectedAddonIds = {};

  @override
  void initState() {
    super.initState();
    // ✅ Fetch real addons from the database on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BookingProvider>(context, listen: false).fetchAvailableAddons();
    });
  }

  // Helper to get Icon based on addon name (optional/fallback)
  IconData _getIconForAddon(String name) {
    if (name.contains("Buffet")) return Icons.set_meal;
    if (name.contains("Cocktail")) return Icons.local_bar;
    if (name.contains("Coffee")) return Icons.coffee;
    if (name.contains("Live")) return Icons.live_tv;
    if (name.contains("DJ")) return Icons.music_note;
    return Icons.add_circle_outline;
  }

  Widget buildServiceCard(Addon addon) {
    final isSelected = selectedAddonIds.contains(addon.id);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedAddonIds.remove(addon.id);
          } else {
            selectedAddonIds.add(addon.id);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.yellow[50] : Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: isSelected ? AppColors.accentGold : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey.shade200,
              child: Icon(_getIconForAddon(addon.name), color: Colors.black),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    addon.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "RM${addon.price.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.accentGold),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: isSelected,
              activeColor: Colors.black,
              onChanged: (value) {
                setState(() {
                  if (value!) {
                    selectedAddonIds.add(addon.id);
                  } else {
                    selectedAddonIds.remove(addon.id);
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<BookingProvider>(context);
    final availableAddons = bookingProvider.availableAddons;

    // Calculate total based on selected IDs
    double addonTotal = availableAddons
        .where((a) => selectedAddonIds.contains(a.id))
        .fold(0.0, (sum, a) => sum + a.price);

    double runningTotal = widget.hall.price + addonTotal;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text("EliteSpace", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: bookingProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentGold))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, dd MMM yyyy').format(widget.selectedDate),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Text("${widget.startTime} – ${widget.endTime}", style: TextStyle(color: Colors.grey.shade600)),

            const SizedBox(height: 30),
            const Text("Available Add-Ons", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),

            if (availableAddons.isEmpty)
              const Text("No add-ons available at this time.")
            else
              ...availableAddons.map((addon) => buildServiceCard(addon)).toList(),

            const SizedBox(height: 120),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Running Total", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                Text("RM ${runningTotal.toStringAsFixed(2)}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  // Pass the full objects to the payment page for easier summary display
                  final selectedList = availableAddons
                      .where((a) => selectedAddonIds.contains(a.id))
                      .toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentPage(
                        hall: widget.hall,
                        selectedAddons: selectedList, // Pass list of Addon objects
                        selectedDate: widget.selectedDate,
                        startTime: widget.startTime,
                        endTime: widget.endTime,
                      ),
                    ),
                  );
                },
                child: const Text("Next: Payment", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}