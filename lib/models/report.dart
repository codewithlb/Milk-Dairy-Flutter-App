class MilkCollectionItem {
  final int id;
  final int farmerId;
  final double quantity;
  final double amount;
  final DateTime collectionDate;

  MilkCollectionItem({
    required this.id,
    required this.farmerId,
    required this.quantity,
    required this.amount,
    required this.collectionDate,
  });

  factory MilkCollectionItem.fromJson(Map<String, dynamic> json) {
    return MilkCollectionItem(
      id: json["id"],
      farmerId: json["farmer_id"],
      quantity: (json["quantity"] as num).toDouble(),
      amount: (json["amount"] as num).toDouble(),
      collectionDate: DateTime.parse(json["collection_date"]),
    );
  }
}

class DailyReport {
  final DateTime date;
  final double totalLiters;
  final double totalAmount;
  final List<MilkCollectionItem> collections;

  DailyReport({
    required this.date,
    required this.totalLiters,
    required this.totalAmount,
    required this.collections,
  });

  factory DailyReport.fromJson(Map<String, dynamic> json) {
    return DailyReport(
      date: DateTime.parse(json["date"]),
      totalLiters: (json["total_liters"] as num).toDouble(),
      totalAmount: (json["total_amount"] as num).toDouble(),
      collections: (json["collections"] as List)
          .map((e) => MilkCollectionItem.fromJson(e))
          .toList(),
    );
  }
}