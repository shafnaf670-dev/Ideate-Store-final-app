import 'package:cloud_firestore/cloud_firestore.dart';

class DbHelper {
  static Future<void> populateProducts() async {
    final CollectionReference products = FirebaseFirestore.instance.collection('products');

    try {
      final Map<String, List<Map<String, String>>> categoryAssets = {
        'Tops': [
          {'title': 'Chic Crop Top', 'price': '\$29.99', 'path': 'assets/images/top/download_1.jpg'},
          {'title': 'Elegant Silk Blouse', 'price': '\$49.99', 'path': 'assets/images/top/download_2.jpg'},
          {'title': 'Urban Graphic Tee', 'price': '\$24.99', 'path': 'assets/images/top/download_3.jpg'},
          {'title': 'Classic Linen Shirt', 'price': '\$39.99', 'path': 'assets/images/top/download_4.jpg'},
          {'title': 'Premium Oversized Hoodie', 'price': '\$54.99', 'path': 'assets/images/top/download_5.jpeg'},
          {'title': 'Basic Ribbed Tank', 'price': '\$19.99', 'path': 'assets/images/top/download_6.jpeg'},
          {'title': 'Cozy Wool Sweater', 'price': '\$59.99', 'path': 'assets/images/top/download_7.jpeg'},
          {'title': 'Vintage Denim Shirt', 'price': '\$44.99', 'path': 'assets/images/top/download_8.jpg'},
        ],
        'Bottoms': [
          {'title': 'High-Waist Skinny Jeans', 'price': '\$59.99', 'path': 'assets/images/bottom/download_1.jpg'},
          {'title': 'Utility Cargo Pants', 'price': '\$64.99', 'path': 'assets/images/bottom/download_2.jpg'},
          {'title': 'Flowy Pleated Skirt', 'price': '\$45.99', 'path': 'assets/images/bottom/download_3.jpg'},
          {'title': 'Slim-Fit Chino Shorts', 'price': '\$34.99', 'path': 'assets/images/bottom/download_4.jpg'},
          {'title': 'Sleek Leather Leggings', 'price': '\$79.99', 'path': 'assets/images/bottom/download_5.jpg'},
          {'title': 'Athletic Fleece Joggers', 'price': '\$49.99', 'path': 'assets/images/bottom/download_6.jpg'},
          {'title': 'Retro Flare Jeans', 'price': '\$69.99', 'path': 'assets/images/bottom/download_7.jpg'},
          {'title': 'Classic Mini Skirt', 'price': '\$39.99', 'path': 'assets/images/bottom/download_8.jpeg'},
        ],
        'Shoes': [
          {'title': 'Minimalist White Sneakers', 'price': '\$89.99', 'path': 'assets/images/shoes/download_1.jpg'},
          {'title': 'Genuine Leather Boots', 'price': '\$129.99', 'path': 'assets/images/shoes/download_2.jpg'},
          {'title': 'Pro Performance Runners', 'price': '\$99.99', 'path': 'assets/images/shoes/download_3.jpeg'},
          {'title': 'Classic Suede Loafers', 'price': '\$110.00', 'path': 'assets/images/shoes/download_4.jpg'},
          {'title': 'Stiletto High Heels', 'price': '\$145.00', 'path': 'assets/images/shoes/download_5.jpg'},
          {'title': 'Casual Leather Sandals', 'price': '\$45.00', 'path': 'assets/images/shoes/download_6.jpg'},
          {'title': 'Comfort Slip-on Shoes', 'price': '\$55.00', 'path': 'assets/images/shoes/download_7.jpg'},
          {'title': 'Rugged Combat Boots', 'price': '\$135.00', 'path': 'assets/images/shoes/download_8.jpg'},
        ],
        'All': [
          {'title': 'Floral Summer Dress', 'price': '\$75.00', 'path': 'assets/images/all/download_1.jpg'},
          {'title': 'Classic Trench Coat', 'price': '\$180.00', 'path': 'assets/images/all/download_2.jpg'},
          {'title': 'Royal Velvet Blazer', 'price': '\$120.00', 'path': 'assets/images/all/download_3.jpg'},
          {'title': 'Soft Knitted Cardigan', 'price': '\$65.00', 'path': 'assets/images/all/download_4.jpg'},
          {'title': 'Evening Party Gown', 'price': '\$250.00', 'path': 'assets/images/all/download_5.jpg'},
          {'title': 'Sporty Windbreaker', 'price': '\$85.00', 'path': 'assets/images/all/download_6.jpg'},
          {'title': 'Luxury Pajama Set', 'price': '\$50.00', 'path': 'assets/images/all/download_7.jpg'},
          {'title': 'Modern One-Piece Swimsuit', 'price': '\$60.00', 'path': 'assets/images/all/download_8.jpg'},
          {'title': 'Cashmere Winter Scarf', 'price': '\$25.00', 'path': 'assets/images/all/download_9.jpg'},
          {'title': 'Wool Knit Beanie', 'price': '\$20.00', 'path': 'assets/images/all/download_10.jpg'},
        ],
        'Bags': [
          {'title': 'Designer Handbag', 'price': '\$135.00', 'path': 'assets/images/bages/download_1.jpg'},
          {'title': 'Travel Duffel Bag', 'price': '\$150.00', 'path': 'assets/images/bages/download_2.jpg'},
          {'title': 'Mini Crossbody', 'price': '\$85.00', 'path': 'assets/images/bages/download_3.jpg'},
          {'title': 'Business Briefcase', 'price': '\$120.00', 'path': 'assets/images/bages/download_4.jpg'},
          {'title': 'Evening Clutch', 'price': '\$95.00', 'path': 'assets/images/bages/download_5.jpg'},
          {'title': 'Canvas Tote', 'price': '\$45.00', 'path': 'assets/images/bages/download_6.jpg'},
          {'title': 'Retro Satchel', 'price': '\$75.00', 'path': 'assets/images/bages/download_7.jpg'},
          {'title': 'Classic Purse', 'price': '\$60.00', 'path': 'assets/images/bages/download_8.jpg'},
        ],
        'Beauty': [
          {'title': 'Luxury Face Cream', 'price': '\$45.00', 'path': 'assets/images/beuty/download_1.jpg'},
          {'title': 'Nourishing Serum', 'price': '\$65.00', 'path': 'assets/images/beuty/download_2.jpg'},
          {'title': 'Matte Lipstick', 'price': '\$25.00', 'path': 'assets/images/beuty/download_3.jpg'},
          {'title': 'Premium Perfume', 'price': '\$120.00', 'path': 'assets/images/beuty/download_4.jpg'},
          {'title': 'Moisturizing Lotion', 'price': '\$35.00', 'path': 'assets/images/beuty/download_5.jpg'},
          {'title': 'Cleansing Oil', 'price': '\$40.00', 'path': 'assets/images/beuty/download_6.jpg'},
          {'title': 'Face Mask', 'price': '\$15.00', 'path': 'assets/images/beuty/download_7.jpg'},
          {'title': 'Eye Cream', 'price': '\$55.00', 'path': 'assets/images/beuty/download_8.jpg'},
        ],
      };

      for (var entry in categoryAssets.entries) {
        String category = entry.key;
        List<Map<String, String>> assets = entry.value;

        // Ensure 20 products per category
        for (int i = 0; i < 20; i++) {
          var asset = assets[i % assets.length];
          String suffix = i >= assets.length ? ' - Edition ${i ~/ assets.length + 1}' : '';
          String productId = '${category.toLowerCase()}_$i';
          String title = '${asset['title']}$suffix';
          
          await products.doc(productId).set({
            'id': productId,
            'title': title,
            'price': asset['price'],
            'description': 'This is a premium $title from IdeateStore. High quality material and stylish design.',
            'imagePath': asset['path'],
            'category': category,
            'stock': 10 + i,
            'sold': 5 + i,
            'thumbnails': [asset['path'], asset['path'], asset['path']],
          }, SetOptions(merge: true));
        }
      }
    } catch (e) {
      print('Firestore Population Error: $e');
    }
    print('Populated products process completed with 20 items per category.');
  }
}
