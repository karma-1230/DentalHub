class ServiceModel {
  final String id;
  final String name;
  final String description;
  final double price;

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  // Convert ServiceModel object to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
    };
  }

  // Create ServiceModel object from JSON
  factory ServiceModel.fromMap(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
    );
  }
}
