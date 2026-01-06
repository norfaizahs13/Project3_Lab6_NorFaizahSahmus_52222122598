import 'package:flutter/material.dart';

// ✅ This model stays so your other pages don't break
class AppUser {
  final int userId;
  final String fullName;
  final String username;
  AppUser({required this.userId, required this.fullName, required this.username});
}

class AuthProvider with ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userRole;
  AppUser? _currentUser; // Keep this to avoid errors in Booking Page

  bool get isLoggedIn => _isLoggedIn;
  String? get userRole => _userRole;
  AppUser? get currentUser => _currentUser;

  // Modified to accept arguments but works like your original code
  Future<bool> login(String username, String password) async {
    _isLoggedIn = true;
    _userRole = (username == 'admin') ? 'admin' : 'user';

    // Simulate a dynamic user object so the Booking Page has an ID to grab
    _currentUser = AppUser(
      userId: 13, // You can change this manually if needed
      fullName: username,
      username: username,
    );

    notifyListeners();
    return true;
  }

  void logout() {
    _isLoggedIn = false;
    _userRole = null;
    _currentUser = null;
    notifyListeners();
  }
}