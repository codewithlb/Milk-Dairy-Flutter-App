import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/payment.dart';

class PaymentService {
  // Replace with your PC's IP address
 

  /// Get all payments
  Future<List<Payment>> getAllPayments() async {
    final response = await http.get(
      Uri.parse("$baseUrl/payments/"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((e) => Payment.fromJson(e)).toList();
    }

    throw Exception("Failed to load payments");
  }

  /// Calculate payment
  Future<void> calculatePayment({
    required int farmerId,
    required String fromDate,
    required String toDate,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/payments/calculate"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "farmer_id": farmerId,
        "from_date": fromDate,
        "to_date": toDate,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to calculate payment");
    }
  }

  /// Approve payment
  Future<void> approvePayment(int paymentId) async {
    final response = await http.put(
      Uri.parse("$baseUrl/payments/$paymentId/approve"),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to approve payment");
    }
  }

  /// Mark payment as paid
  Future<void> markAsPaid({
    required int paymentId,
    required String paymentMethod,
  }) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/payments/$paymentId/pay"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "payment_method": paymentMethod,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to mark payment as paid");
    }
  }

  /// Farmer payment history
  Future<List<Payment>> getFarmerPayments(int farmerId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/payments/farmer/$farmerId"),
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((e) => Payment.fromJson(e)).toList();
    }

    throw Exception("Failed to load farmer payments");
  }

  /// Receipt download URL
  String receiptUrl(int paymentId) {
    return "$baseUrl/payments/$paymentId/receipt";
  }
}