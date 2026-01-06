import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/hall.dart';
import '../theme/app_colors.dart';
import '../providers/auth_provider.dart';
import 'hall_details_page.dart';
import 'login_page.dart';

class HallPreviewPage extends StatelessWidget {
  final Hall hall;

  const HallPreviewPage({
    super.key,
    required this.hall,
  });

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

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
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hall.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            _card(
              height: 180,
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      hall.imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [Colors.black26, Colors.transparent],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _infoRow("Capacity", "${hall.capacity} guests"),
            _infoRow("Hall Type", "Premium Event Hall"),
            _infoRow("Cancellation", "Flexible"),
            _infoRow("Deposit", "RM ${(hall.price * 0.5).toStringAsFixed(0)}"),

            const Spacer(),

            Center(
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 4,
                  ),
                  onPressed: () {
                    if (auth.isLoggedIn) {
                      // 1. If logged in, proceed to HallDetailsPage (or your booking page)
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HallDetailsPage(hall: hall),
                        ),
                      );
                    } else {
                      // 2. If NOT logged in, redirect to LoginPage
                      // Note: You are passing the 'hall' object to the LoginPage
                      // so the app knows which hall they wanted after they finish logging in.
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LoginPage(hall: hall),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    "Book",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _card({required double height, required Widget child}) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.black54),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
