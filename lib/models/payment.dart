class Payment {
  final int id;
  final int farmerId;
  final String farmerName;
  final String fromDate;
  final String toDate;
  final double totalLiters;
  final double totalAmount;
  final String status;

  Payment({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.fromDate,
    required this.toDate,
    required this.totalLiters,
    required this.totalAmount,
    required this.status,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json["id"],
      farmerId: json["farmer_id"],
      farmerName: json["farmer_name"] ?? "Unknown Farmer",
      fromDate: json["from_date"],
      toDate: json["to_date"],
      totalLiters:
          (json["total_liters"] as num).toDouble(),
      totalAmount:
          (json["total_amount"] as num).toDouble(),
      status: json["status"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "farmer_id": farmerId,
      "farmer_name": farmerName,
      "from_date": fromDate,
      "to_date": toDate,
      "total_liters": totalLiters,
      "total_amount": totalAmount,
      "status": status,
    };
  }
}