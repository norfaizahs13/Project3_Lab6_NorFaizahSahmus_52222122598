class Hall {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final int capacity;
  final int sqft;
  final String location;

  Hall({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.capacity,
    required this.sqft,
    required this.location,
  });

  // -------------------------------
  // Convert JSON (Map) to Hall object
  // -------------------------------
  factory Hall.fromJson(Map<String, dynamic> json) {
    return Hall(
      id: json['id'].toString(), // Changed from 'hall_id' to 'id'
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl: json['image_url'] ?? '', // Changed from 'imageUrl' to 'image_url'
      capacity: int.tryParse(json['capacity'].toString()) ?? 0,
      sqft: int.tryParse(json['sqft'].toString()) ?? 0,
      location: json['location'] ?? '',
    );
  }
}
