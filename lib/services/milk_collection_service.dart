import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/milk_collection.dart';
import 'api_service.dart';

class MilkCollectionService {
  
  static Future<List<MilkCollection>> getMilkCollections() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.get(
      Uri.parse("${ApiService.baseUrl}/milk-collections/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data
          .map((e) => MilkCollection.fromJson(e))
          .toList();
    }

    throw Exception(response.body);
  }

  static Future<bool> createMilkCollection({
    required int farmerId,
    required DateTime collectionDate,
    required String shift,
    required double quantity,
    required double fat,
    required double snf,
    required double rate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.post(
      Uri.parse("${ApiService.baseUrl}/milk-collections/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "farmer_id": farmerId,
        "collection_date":
            collectionDate.toIso8601String().split("T")[0],
        "shift": shift,
        "quantity": quantity,
        "fat": fat,
        "snf": snf,
        "rate": rate,
      }),
    );

    return response.statusCode == 200 ||
        response.statusCode == 201;
  }

  static Future<bool> updateMilkCollection({
    required int id,
    required double quantity,
    required double fat,
    required double snf,
    required double rate,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.put(
      Uri.parse("${ApiService.baseUrl}/milk-collections/$id"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "quantity": quantity,
        "fat": fat,
        "snf": snf,
        "rate": rate,
      }),
    );

    return response.statusCode == 200;
  }

  static Future<bool> deleteMilkCollection(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    final response = await http.delete(
      Uri.parse("${ApiService.baseUrl}/milk-collections/$id"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    return response.statusCode == 200;
  }
}