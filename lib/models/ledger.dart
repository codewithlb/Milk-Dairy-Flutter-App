class PaymentItem {
  final int id;
  final double totalAmount;
  final String status;

  PaymentItem({
    required this.id,
    required this.totalAmount,
    required this.status,
  });

  factory PaymentItem.fromJson(
    Map<String, dynamic> json,
  ) {
    return PaymentItem(
      id: json["id"],
      totalAmount:
          (json["total_amount"] as num).toDouble(),
      status: json["status"] ?? "",
    );
  }
}

class FarmerLedger {
  final int farmerId;
  final String fromDate;
  final String toDate;
  final int totalCollections;
  final double totalLiters;
  final double totalAmount;
  final List<PaymentItem> payments;

  FarmerLedger({
    required this.farmerId,
    required this.fromDate,
    required this.toDate,
    required this.totalCollections,
    required this.totalLiters,
    required this.totalAmount,
    required this.payments,
  });

  factory FarmerLedger.fromJson(
    Map<String, dynamic> json,
  ) {
    final List paymentData =
        json["payments"] ?? [];

    return FarmerLedger(
      farmerId: json["farmer_id"],
      fromDate: json["from_date"],
      toDate: json["to_date"],
      totalCollections:
          json["total_collections"] ?? 0,
      totalLiters:
          (json["total_liters"] as num).toDouble(),
      totalAmount:
          (json["total_amount"] as num).toDouble(),
      payments: paymentData
          .map(
            (e) => PaymentItem.fromJson(e),
          )
          .toList(),
    );
  }
}