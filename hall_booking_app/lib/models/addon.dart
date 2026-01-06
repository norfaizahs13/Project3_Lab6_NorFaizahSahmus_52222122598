class Addon {
  final int id;
  final String name;
  final double price;

  Addon({required this.id, required this.name, required this.price});

  factory Addon.fromJson(Map<String, dynamic> json) {
    return Addon(
      id: int.parse(json['addon_id'].toString()),
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}