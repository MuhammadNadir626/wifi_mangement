
class InternetPackage {
  String name;
  String speed;
  double price;

  InternetPackage({
    required this.name,
    required this.speed,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'speed': speed,
      'price': price,
    };
  }

  factory InternetPackage.fromJson(Map<String, dynamic> json) {
    return InternetPackage(
      name: json['name'] ?? '',
      speed: json['speed'] ?? '',
      price: (json['price'] as num).toDouble(),
    );
  }
}
