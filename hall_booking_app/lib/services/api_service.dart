import 'dart:convert';
import 'package:http/http.dart' as http;

// Test API connectivity
Future<String> testApi() async {
  var url = Uri.parse('http://10.0.2.2/hall_booking_backend/public/index.php?halls');
  try {
    var response = await http.get(url);
    if (response.statusCode == 200) {
      return 'API working! Response: ${response.body}';
    } else {
      return 'API failed with status: ${response.statusCode}';
    }
  } catch (e) {
    return 'Error connecting to API: $e';
  }
}

// Fetch halls data from API
Future<List<Map<String, dynamic>>> fetchHallsFromApi() async {
  // 1. Correct URL for Emulator with the endpoint parameter
  var url = Uri.parse('http://10.0.2.2/hall_booking_backend/public/index.php?endpoint=halls');

  try {
    var response = await http.get(url);

    if (response.statusCode == 200) {
      // 2. Your API returns a direct List [ {...}, {...} ]
      List<dynamic> hallList = json.decode(response.body);

      // 3. Convert each dynamic item to a Map
      return hallList.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      print('Failed to fetch halls. Status code: ${response.statusCode}');
      return [];
    }
  } catch (e) {
    print('Error fetching halls: $e');
    return [];
  }
}
