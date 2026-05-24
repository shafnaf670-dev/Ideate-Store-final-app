class CartItem {
  final String id;
  final String productId;
  final String title;
  final double price;
  final String imagePath;
  int quantity;

  CartItem({
    required this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.imagePath,
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'title': title,
      'price': price,
      'imagePath': imagePath,
      'quantity': quantity,
    };
  }

  factory CartItem.fromFirestore(String id, Map<String, dynamic> data) {
    return CartItem(
      id: id,
      productId: data['productId'] ?? '',
      title: data['title'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imagePath: data['imagePath'] ?? '',
      quantity: data['quantity'] ?? 1,
    );
  }
}
