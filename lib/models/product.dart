class Product {
  final int id;
  final String title, image, description;
  final double price;
  Product.fromJson(Map<String, dynamic> json)
    : id = json['id'],
      title = json['title'],
      image = json['thumbnail'],
      description = json['description'],
      price = (json['price'] as num).toDouble();
}
