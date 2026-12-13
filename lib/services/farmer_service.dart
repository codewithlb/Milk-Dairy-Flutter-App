import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/farmer.dart';
import 'api_service.dart';

class FarmerService {
 
  static Future<List<Farmer>> getFarmers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/farmers/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Farmer.fromJson(e)).toList();
    }

    throw Exception(response.body);
  }

  static Future<bool> createFarmer({
    required String name,
    required String mobile,
    required String address,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.post(
      Uri.parse("${ApiService.baseUrl}/farmers/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "mobile": mobile,
        "address": address,
      }),
    );

    return response.statusCode == 200 ||
        response.statusCode == 201;
  }

  static Future<bool> updateFarmer({
    required int id,
    required String name,
    required String mobile,
    required String address,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.put(
      Uri.parse("${ApiService.baseUrl}/farmers/$id"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "mobile": mobile,
        "address": address,
      }),
    );

    return response.statusCode == 200;
  }

  static Future<bool> deleteFarmer(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.delete(
      Uri.parse("${ApiService.baseUrl}/farmers/$id"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    return response.statusCode == 200;
  }
}