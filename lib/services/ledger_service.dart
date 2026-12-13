import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ledger.dart';
import 'api_service.dart';

class LedgerService {
  Future<FarmerLedger> getLedger({
    required int farmerId,
    required String fromDate,
    required String toDate,
  }) async {
    final prefs =
        await SharedPreferences.getInstance();

    final token =
        prefs.getString("access_token");

    if (token == null) {
      throw Exception("User not logged in");
    }

    // Remove accidental spaces
    // and make sure only the date is sent.
    final cleanFromDate =
        fromDate.trim();

    final cleanToDate =
        toDate.trim();

    final uri = Uri.parse(
      "${ApiService.baseUrl}/ledger/$farmerId"
      "?from_date=$cleanFromDate"
      "&to_date=$cleanToDate",
    );

    print("Ledger URL: $uri");

    final response = await http.get(
      uri,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print(
      "Ledger Status: ${response.statusCode}",
    );

    print(
      "Ledger Response: ${response.body}",
    );

    if (response.statusCode == 200) {
      return FarmerLedger.fromJson(
        jsonDecode(response.body),
      );
    }

    throw Exception(
      "Failed to load ledger: ${response.body}",
    );
  }
}