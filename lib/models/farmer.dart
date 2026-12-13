class Farmer {
  final int id;
  final String name;
  final String mobile;
  final String address;

  Farmer({
    required this.id,
    required this.name,
    required this.mobile,
    required this.address,
  });

  factory Farmer.fromJson(Map<String, dynamic> json) {
    return Farmer(
      id: json["id"],
      name: json["name"],
      mobile: json["mobile"],
      address: json["address"],
    );
  }
}