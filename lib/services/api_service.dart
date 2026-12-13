import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
static const String baseUrl =
    "https://milk-dairy-backend-vatt.onrender.com";

  static Future<void> testConnection() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/"));

      print("Status Code: ${response.statusCode}");
      print("Response: ${response.body}");
    } catch (e) {
      print("Error: $e");
    }
  }
}