import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/dashboard.dart';
import 'api_service.dart';

class DashboardService {
  /// Get Dashboard Data
  
  static Future<Dashboard> getDashboard() async {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/dashboard/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return Dashboard.fromJson(
        jsonDecode(response.body),
      );
    }

    if (response.statusCode == 401) {
      throw Exception("Unauthorized. Please login again.");
    }

    if (response.statusCode == 404) {
      throw Exception("Dashboard API not found.");
    }

    throw Exception(
      "Failed to load dashboard (${response.statusCode})\n${response.body}",
    );
  }
}