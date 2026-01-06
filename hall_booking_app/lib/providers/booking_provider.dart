import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking.dart';

// ✅ Add-on model defined here or in a separate file
class Addon {
  final int id;
  final String name;
  final double price;

  Addon({required this.id, required this.name, required this.price});

  factory Addon.fromJson(Map<String, dynamic> json) {
    return Addon(
      id: int.parse(json['addon_id'].toString()),
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}

class BookingProvider extends ChangeNotifier {
  List<Booking> _bookings = [];
  List<Addon> _availableAddons = []; // ✅ Store addons from DB
  bool _isLoading = false;

  List<Booking> get bookings => _bookings;
  List<Addon> get availableAddons => _availableAddons; // ✅ Getter for UI
  bool get isLoading => _isLoading;

  final String _baseUrl = 'http://10.0.2.2/hall_booking_backend/public/index.php';

  // --- FETCH AVAILABLE ADD-ONS ---
  // ✅ Call this on your booking selection page to show PA System, Buffet, etc.
  Future<void> fetchAvailableAddons() async {
    try {
      final response = await http.get(Uri.parse('$_baseUrl?endpoint=addons'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _availableAddons = data.map((item) => Addon.fromJson(item)).toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Fetch Addons Error: $e");
    }
  }

  // --- FETCH BOOKINGS ---
  Future<void> fetchBookings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(Uri.parse('$_baseUrl?endpoint=bookings'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _bookings = data.map((jsonItem) => Booking.fromJson(jsonItem)).toList();
      }
    } catch (e) {
      debugPrint("Fetch Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- ADD BOOKING (WITH ADD-ONS) ---
  Future<void> addBooking(Booking booking, List<int> selectedAddonIds) async {
    final url = Uri.parse('$_baseUrl?endpoint=bookings');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'user_id': 13,
          'hall_id': booking.hallId,
          'booking_date': booking.bookingDate.toIso8601String().split('T')[0],
          'start_time': booking.startTime,
          'end_time': booking.endTime,
          'total_price': booking.totalAmount,
          'status': booking.status,
          'addons': selectedAddonIds, // ✅ Array sent to PHP for 'booking_addons' table
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("Booking with Add-ons Success: ${response.body}");
        await fetchBookings();
      }
    } catch (e) {
      debugPrint("Add Booking Error: $e");
    }
  }

  // --- UPDATE BOOKING ---
  Future<void> updateBooking(Booking updatedBooking) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?endpoint=update_booking'),
        headers: {"Content-Type": "application/json"},
        body: json.encode({
          'id': updatedBooking.id,
          'booking_date': updatedBooking.bookingDate.toIso8601String().split('T')[0],
          'start_time': updatedBooking.startTime,
          'end_time': updatedBooking.endTime,
        }),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final index = _bookings.indexWhere((b) => b.id == updatedBooking.id);
          if (index != -1) {
            _bookings[index] = updatedBooking;
            notifyListeners();
          }
          debugPrint("Update Sync Success");
        }
      }
    } catch (e) {
      debugPrint("Update Sync Error: $e");
    }
  }

  // --- CANCEL BOOKING ---
  Future<void> cancelBookingById(String id) async {
    final url = Uri.parse('$_baseUrl?endpoint=cancel_booking');

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: json.encode({'id': id}),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final index = _bookings.indexWhere((b) => b.id == id);
          if (index != -1) {
            _bookings[index] = _bookings[index].copyWith(status: "CANCELLED");
            notifyListeners();
          }
          debugPrint("Cancel Sync Success");
        }
      }
    } catch (e) {
      debugPrint("Cancel Sync Error: $e");
    }
  }
}