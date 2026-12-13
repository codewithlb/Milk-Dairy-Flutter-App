import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/report.dart';

class ReportService {
  // Change this to your FastAPI server URL
static const String baseUrl =
    "https://milk-dairy-backend-vatt.onrender.com";

  Future<DailyReport> getDailyReport(DateTime date) async {
    final dateString =
        "${date.year.toString().padLeft(4, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')}";

    final uri = Uri.parse(
      "$baseUrl/reports/daily?report_date=$dateString",
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return DailyReport.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load report");
    }
  }
}