class MilkCollection {
  final int id;
  final int farmerId;
  final String farmerName;
  final DateTime collectionDate;
  final String shift;
  final double quantity;
  final double fat;
  final double snf;
  final double rate;
  final double amount;

  MilkCollection({
    required this.id,
    required this.farmerId,
    required this.farmerName,
    required this.collectionDate,
    required this.shift,
    required this.quantity,
    required this.fat,
    required this.snf,
    required this.rate,
    required this.amount,
  });

  factory MilkCollection.fromJson(Map<String, dynamic> json) {
    return MilkCollection(
      id: json["id"],
      farmerId: json["farmer_id"],
      farmerName: json["farmer_name"],
      collectionDate: DateTime.parse(json["collection_date"]),
      shift: json["shift"],
      quantity: (json["quantity"] as num).toDouble(),
      fat: (json["fat"] as num).toDouble(),
      snf: (json["snf"] as num).toDouble(),
      rate: (json["rate"] as num).toDouble(),
      amount: (json["amount"] as num).toDouble(),
    );
  }
}