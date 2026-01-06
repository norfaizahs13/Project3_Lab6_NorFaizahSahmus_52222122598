import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import 'edit_booking_page.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  @override
  void initState() {
    super.initState();
    // ✅ Trigger fetch when the page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().fetchBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Bookings")),
      body: Consumer<BookingProvider>(
        builder: (context, provider, child) {
          // 1. Show Loading Spinner
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Show Empty State if no bookings found
          if (provider.bookings.isEmpty) {
            return const Center(
              child: Text("No bookings found.\nTry making a reservation!",
                  textAlign: TextAlign.center),
            );
          }

          // 3. Build the List
          return ListView.builder(
            itemCount: provider.bookings.length,
            itemBuilder: (context, index) {
              final booking = provider.bookings[index];
              return ListTile(
                title: Text(booking.hallName),
                subtitle: Text("${booking.startTime} - ${booking.endTime}"),
                trailing: Text(booking.status.toUpperCase(),
                    style: TextStyle(color: booking.status == 'CANCELLED' ? Colors.red : Colors.green)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditBookingPage(booking: booking)),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}