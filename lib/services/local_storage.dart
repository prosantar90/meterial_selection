import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String keyProjects = "projects_list";

  // Save full project list
  static Future<void> saveProjects(List<Map<String, dynamic>> projects) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(projects);
    await prefs.setString(keyProjects, jsonString);
  }

  // Load project list
  static Future<List<Map<String, dynamic>>> loadProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(keyProjects);
    if (jsonString == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((e) => e as Map<String, dynamic>).toList();
  }
}
