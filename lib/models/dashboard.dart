class Dashboard {
  final int totalFarmers;
  final double totalMilkCollected;
  final double todayMilkCollection;
  final double totalPayments;
  final int pendingPayments;
  final int approvedPayments;
  final int paidPayments;

  Dashboard({
    required this.totalFarmers,
    required this.totalMilkCollected,
    required this.todayMilkCollection,
    required this.totalPayments,
    required this.pendingPayments,
    required this.approvedPayments,
    required this.paidPayments,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    return Dashboard(
      totalFarmers: json["total_farmers"],
      totalMilkCollected:
          (json["total_milk_collected"] as num).toDouble(),
      todayMilkCollection:
          (json["today_milk_collection"] as num).toDouble(),
      totalPayments:
          (json["total_payments"] as num).toDouble(),
      pendingPayments: json["pending_payments"],
      approvedPayments: json["approved_payments"],
      paidPayments: json["paid_payments"],
    );
  }
}