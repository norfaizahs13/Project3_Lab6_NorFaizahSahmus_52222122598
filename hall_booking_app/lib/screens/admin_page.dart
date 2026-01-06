import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'hall_manage.dart';
import 'view_reports.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: AppColors.primaryDark,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🌟 Welcome Section
            Text(
              "Welcome, Admin",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 20),

            // 📊 Dashboard Cards
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                DashboardCard(
                  icon: Icons.book_online,
                  title: "Bookings",
                  value: "128",
                  color: AppColors.accentGold,
                ),
                DashboardCard(
                  icon: Icons.people,
                  title: "Users",
                  value: "42",
                  color: AppColors.primary,
                ),
                DashboardCard(
                  icon: Icons.attach_money,
                  title: "Revenue",
                  value: "RM5.2k",
                  color: AppColors.primaryDark,
                ),
              ],
            ),

            const SizedBox(height: 30),

            // 🛠 Action Buttons
            Text(
              "Actions",
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),

            // ✅ Manage Halls Button
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageHallsPage()),
                );
              },
              icon: const Icon(Icons.home_work, color: AppColors.textOnDark),
              label: const Text(
                "Manage Halls",
                style: TextStyle(color: AppColors.textOnDark),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
            const SizedBox(height: 15),

            // ✅ View Reports Button
            OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ViewReportsPage()),
                );
              },
              icon: const Icon(Icons.bar_chart, color: AppColors.primary),
              label: const Text(
                "View Reports",
                style: TextStyle(color: AppColors.primary),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 Dashboard Card Widget
class DashboardCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const DashboardCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 10),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
