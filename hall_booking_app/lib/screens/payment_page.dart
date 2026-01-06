import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'booking_confirmed_page.dart';
import '../theme/app_colors.dart';
import '../models/hall.dart';
import '../providers/booking_provider.dart';

class PaymentPage extends StatefulWidget {
  final Hall hall;
  final List<Addon> selectedAddons; // Changed from Set<String> to List<Addon>
  final DateTime selectedDate;
  final String startTime;
  final String endTime;

  const PaymentPage({
    super.key,
    required this.hall,
    required this.selectedAddons,
    required this.selectedDate,
    required this.startTime,
    required this.endTime,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String? selectedPayment;
  final double cleaningFee = 170.50;

  @override
  Widget build(BuildContext context) {
    // 1. Calculations
    double basePrice = widget.hall.price;
    double deposit = basePrice * 0.5; // 50% Deposit

    double addonTotal = widget.selectedAddons.fold(
      0.0, (sum, item) => sum + item.price,
    );

    double subtotal = basePrice + cleaningFee + addonTotal;
    double serviceCharge = subtotal * 0.05;
    double total = subtotal + serviceCharge;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      appBar: AppBar(
        title: const Text(
          "EliteSpace",
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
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
            // Hall Info Header
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                widget.hall.imageUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.hall.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              'RM${widget.hall.price.toStringAsFixed(2)}',
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: AppColors.accentGold),
            ),
            const SizedBox(height: 20),

            // Payment Summary Section
            Row(
              children: const [
                Icon(Icons.payment, color: Colors.black, size: 24),
                SizedBox(width: 8),
                Text("Payment Summary",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 6)),
                ],
              ),
              child: Column(
                children: [
                  _priceRow("Base Price", basePrice),
                  _priceRow("Deposit (50%)", deposit),
                  _priceRow("Cleaning Fee", cleaningFee),

                  if (widget.selectedAddons.isNotEmpty) ...[
                    const Divider(height: 24),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Add-ons",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    // Show individual addon prices
                    ...widget.selectedAddons.map((addon) =>
                        _priceRow(addon.name, addon.price)
                    ).toList(),
                  ],

                  const Divider(height: 24),
                  _priceRow("Service Charge (5%)", serviceCharge),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Total Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.yellow[50],
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accentGold.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Total Payable",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(
                    "RM${total.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Payment Method Selection
            const Text("Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _paymentOption("online", "Online Banking"),
            _paymentOption("cash", "Cash"),

            const SizedBox(height: 30),
          ],
        ),
      ),

      // Bottom Action Button
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGold,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              if (selectedPayment == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please select a payment method.")),
                );
                return;
              }

              // Extract only the IDs from the addon objects to send to the backend
              List<int> addonIds = widget.selectedAddons.map((a) => a.id).toList();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingConfirmedPage(
                    hallId: widget.hall.id.toString(),
                    hallName: widget.hall.name,
                    bookingDate: widget.selectedDate,
                    startTime: widget.startTime,
                    endTime: widget.endTime,
                    totalAmount: total,
                    selectedAddons: addonIds, // Pass the clean list of IDs
                  ),
                ),
              );
            },
            child: Text(
              "Confirm & Pay (RM${total.toStringAsFixed(2)})",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black87)),
          Text("RM${amount.toStringAsFixed(2)}",
              style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _paymentOption(String value, String label) {
    bool isSelected = selectedPayment == value;
    return GestureDetector(
      onTap: () => setState(() => selectedPayment = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? Colors.yellow[50] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.accentGold : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Radio<String>(
              value: value,
              groupValue: selectedPayment,
              activeColor: Colors.black,
              onChanged: (v) => setState(() => selectedPayment = v),
            ),
          ],
        ),
      ),
    );
  }
}