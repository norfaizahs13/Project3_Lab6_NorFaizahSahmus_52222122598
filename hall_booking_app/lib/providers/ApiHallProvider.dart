import 'package:flutter/material.dart';
import '../models/hall.dart';
import '../services/api_service.dart';

class ApiHallProvider with ChangeNotifier {
  List<Hall> _halls = [];
  bool _isLoading = false;

  List<Hall> get halls => _halls;
  bool get isLoading => _isLoading;

  /// Call this to fetch halls from the API
  Future<void> fetchHalls() async {
    _isLoading = true;
    notifyListeners();

    try {
      // fetchHallsFromApi() returns List<Map<String, dynamic>>
      final data = await fetchHallsFromApi();

      // Convert each map to Hall object
      _halls = data.map((json) => Hall.fromJson(json)).toList();
    } catch (e) {
      print('Error fetching halls: $e');
      _halls = [];
    }

    _isLoading = false;
    notifyListeners();
  }
}
