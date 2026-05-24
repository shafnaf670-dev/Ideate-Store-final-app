import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String title;
  final String price;
  final String imagePath;
  final String category;
  final String description;
  final List<String> thumbnails;
  final int stock;
  final int sold;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imagePath,
    required this.category,
    required this.description,
    required this.thumbnails,
    this.stock = 0,
    this.sold = 0,
  });

  factory Product.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Product(
      id: doc.id,
      title: data['title'] ?? '',
      price: data['price'] ?? '',
      imagePath: data['imagePath'] ?? '',
      category: data['category'] ?? '',
      description: data['description'] ?? '',
      thumbnails: List<String>.from(data['thumbnails'] ?? []),
      stock: data['stock'] ?? 0,
      sold: data['sold'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'price': price,
      'imagePath': imagePath,
      'category': category,
      'description': description,
      'thumbnails': thumbnails,
      'stock': stock,
      'sold': sold,
    };
  }
}
