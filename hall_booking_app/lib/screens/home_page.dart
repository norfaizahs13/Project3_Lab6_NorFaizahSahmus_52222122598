import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ApiHallProvider.dart';
import '../providers/auth_provider.dart'; // Added to handle logout/user state
import '../widgets/hall_list_item.dart';
import '../theme/app_colors.dart'; // Ensure you have this for styling
import 'my_bookings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    // Fetch halls when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ApiHallProvider>(context, listen: false).fetchHalls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final apiHallProvider = Provider.of<ApiHallProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final halls = apiHallProvider.halls;
    final isLoading = apiHallProvider.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text("EliteSpace"),
        // ✅ The leading icon now opens the Drawer
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),

      // ✅ ADDED DRAWER: This provides the link to My Bookings
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primaryDark),
              accountName: Text(authProvider.isLoggedIn ? "Welcome Back!" : "Guest User"),
              accountEmail: Text(authProvider.isLoggedIn ? "Active Session" : "Please login to book"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: AppColors.accentGold,
                child: Icon(Icons.person, color: Colors.black),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.book_online),
              title: const Text("My Bookings"),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyBookingsPage()),
                );
              },
            ),
            const Divider(),
            if (authProvider.isLoggedIn)
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout", style: TextStyle(color: Colors.red)),
                onTap: () {
                  authProvider.logout();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Logged out successfully")),
                  );
                },
              ),
          ],
        ),
      ),

      body: Column(
        children: [
          if (isLoading)
            const LinearProgressIndicator(color: AppColors.accentGold),

          if (!isLoading && halls.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  "No halls available.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ),

          if (!isLoading && halls.isNotEmpty)
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 10),
                itemCount: halls.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  return HallListItem(hall: halls[i]);
                },
              ),
            ),

          /// Banner - Optional: You can replace this with an Image.asset if you have one
          Container(
            height: 100,
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(15),
            ),
            alignment: Alignment.center,
            child: const Text(
              "Premium Hall Selection",
              style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        ],
      ),
    );
  }
}