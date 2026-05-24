import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class TopsPage extends StatelessWidget {
  const TopsPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> topsAssets = [
      {'title': 'Chic Crop Top', 'price': '\$29.99', 'path': 'assets/images/top/download_1.jpg'},
      {'title': 'Elegant Silk Blouse', 'price': '\$49.99', 'path': 'assets/images/top/download_2.jpg'},
      {'title': 'Urban Graphic Tee', 'price': '\$24.99', 'path': 'assets/images/top/download_3.jpg'},
      {'title': 'Classic Linen Shirt', 'price': '\$39.99', 'path': 'assets/images/top/download_4.jpg'},
      {'title': 'Premium Oversized Hoodie', 'price': '\$54.99', 'path': 'assets/images/top/download_5.jpeg'},
      {'title': 'Basic Ribbed Tank', 'price': '\$19.99', 'path': 'assets/images/top/download_6.jpeg'},
      {'title': 'Cozy Wool Sweater', 'price': '\$59.99', 'path': 'assets/images/top/download_7.jpeg'},
      {'title': 'Vintage Denim Shirt', 'price': '\$44.99', 'path': 'assets/images/top/download_8.jpg'},
    ];

    return List.generate(20, (i) {
      final asset = topsAssets[i % topsAssets.length];
      final suffix = i >= topsAssets.length ? ' - Edition ${i ~/ topsAssets.length + 1}' : '';
      return Product(
        id: 'top_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Premium top.',
        imagePath: asset['path']!,
        category: 'Tops',
        stock: 10 + i,
        sold: 5 + i,
        thumbnails: [asset['path']!, asset['path']!, asset['path']!],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const StatusBarMockup(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(color: Color(0xFFD67B48), shape: BoxShape.circle),
                        child: Icon(Icons.arrow_back_ios_new, color: isDark ? Colors.white : Colors.black, size: 20),
                      ),
                    ),
                  ),
                  const Text('Tops', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('category', isEqualTo: 'Tops')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48)));
                  }

                  List<Product> products;
                  if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                    products = snapshot.data!.docs.map((doc) => Product.fromFirestore(doc)).toList();
                  } else {
                    products = getFallbackProducts();
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) => ProductCard(product: products[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(),
    );
  }
}
