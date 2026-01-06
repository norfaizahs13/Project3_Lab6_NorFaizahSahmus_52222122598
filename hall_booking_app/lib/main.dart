import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ MODELS & SERVICES
import 'models/hall.dart';
import 'services/api_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

// ✅ SCREENS
import 'screens/home_page.dart';
import 'screens/hall_preview_page.dart';
import 'screens/login_page.dart';
import 'screens/my_bookings_page.dart';

// ✅ PROVIDERS
import 'providers/ApiHallProvider.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/hall_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => HallProvider()),
        // fetchHalls is called immediately on app start
        ChangeNotifierProvider(create: (_) => ApiHallProvider()..fetchHalls()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'EliteSpace',
        theme: AppTheme.lightTheme,
        home: const HomePage(),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final hallProvider = Provider.of<ApiHallProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final halls = hallProvider.halls;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EliteSpace', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnDark,
        elevation: 0,
        actions: [
          // 1. Show Admin Tag if logged in as admin
          if (authProvider.isLoggedIn && authProvider.userRole == 'admin')
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Text("ADMIN",
                    style: TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.bold)),
              ),
            ),

          // 2. Dynamic Login/Logout Button
          authProvider.isLoggedIn
              ? IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authProvider.logout(),
          )
              : IconButton(
            icon: const Icon(Icons.login),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginPage(hall: null)),
              );
            },
          ),
        ],
      ),

      // ✅ SIDEBAR (DRAWER) RESTORED
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primaryDark),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Menu',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  if (authProvider.isLoggedIn)
                    Text(
                      "Status: Logged In",
                      style: TextStyle(color: AppColors.accentGold.withOpacity(0.8), fontSize: 14),
                    ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('My Bookings'),
              onTap: () {
                Navigator.pop(context); // Close drawer
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyBookingsPage()),
                );
              },
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // Show progress bar while fetching from DB
          if (hallProvider.isLoading) const LinearProgressIndicator(color: AppColors.accentGold),

          Expanded(
            child: hallProvider.isLoading && halls.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : halls.isEmpty
                ? const Center(child: Text("No halls found. Check your database connection."))
                : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: halls.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, idx) {
                final hall = halls[idx];
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    // Automatically handles guest vs user login flow via the Book button in Preview
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => HallPreviewPage(hall: hall)),
                    );
                  },
                  child: _buildHallCard(context, hall),
                );
              },
            ),
          ),

          // ✅ BANNER RESTORED
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
                image: const DecorationImage(
                  image: AssetImage('assets/banner1.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // UI Helper for Hall Card
  Widget _buildHallCard(BuildContext context, Hall hall) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              hall.imageUrl,
              width: 95,
              height: 75,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
              const Icon(Icons.broken_image, size: 50),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hall.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(hall.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'RM ${hall.price.toStringAsFixed(0)}',
            style: const TextStyle(color: AppColors.accentGold, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}