import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // 🚨 IMPORTANT: Change based on device type
  // Android Emulator:
  // static const String url = "http://10.0.2.2/meterial/login.php";

  // Real device (same Wi-Fi)
  static const String url = "https://app.conceptionsindia.in/login.php";

  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        body: {"email": email, "password": password},
      ).timeout(const Duration(seconds: 8));

      return json.decode(response.body);
    } on TimeoutException {
      return {
        "status": "error",
        "message": "Server timeout — check connection"
      };
    } catch (e) {
      return {"status": "error", "message": "Unexpected error: $e"};
    }
  }

  static Future saveUser(Map<String, dynamic> user) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("user", json.encode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("user");
    if (data != null) return json.decode(data);
    return null;
  }

  static Future logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("user");
  }
}
