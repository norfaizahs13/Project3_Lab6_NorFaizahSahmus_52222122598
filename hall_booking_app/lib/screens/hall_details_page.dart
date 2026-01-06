import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../models/hall.dart';
import 'datetime_page.dart';

class HallDetailsPage extends StatelessWidget {
  final Hall hall;

  const HallDetailsPage({
    super.key,
    required this.hall,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.black, // Black like other pages
        automaticallyImplyLeading: true,
        title: const Text(
          "EliteSpace", // Replace AppBar title
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hall name under EliteSpace
            Text(
              hall.name,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            // Intro text
            const Text(
              "Review the details of your selected venue",
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            // Hall image
            Container(
              height: 160,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  hall.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Description
            Text(
              hall.description,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),

            // Information box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _InfoItem(
                          title: "Capacity",
                          value: "${hall.capacity} guests",
                        ),
                      ),
                      Expanded(
                        child: _InfoItem(
                          title: "Location",
                          value: hall.location, // dynamic
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoItem(
                          title: "Hall Size",
                          value: "${hall.sqft} sq ft", // dynamic
                        ),
                      ),
                      Expanded(
                        child: _InfoItem(
                          title: "Base Price",
                          value: "RM ${hall.price.toStringAsFixed(0)}",
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),



            const SizedBox(height: 24),

            // Amenities
            const Text(
              "Amenities",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [
                AmenityChip(label: "Premium Sound System"),
                AmenityChip(label: "Catering Kitchen"),
                AmenityChip(label: "Air Conditioning"),
                AmenityChip(label: "Dance Floor"),
                AmenityChip(label: "Parking Area"),
                AmenityChip(label: "LED Lighting"),
              ],
            ),

            const SizedBox(height: 40),

            // CTA Button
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
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SelectDateTimePage(hall: hall),
                      ),
                    );
                  },
                  child: const Text(
                    "Next: Select Date & Time",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

// Info item widget
class _InfoItem extends StatelessWidget {
  final String title;
  final String value;

  const _InfoItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

// Amenity chip
class AmenityChip extends StatelessWidget {
  final String label;
  const AmenityChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.black.withOpacity(0.05),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}