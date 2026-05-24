import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class BottomsPage extends StatelessWidget {
  const BottomsPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> bottomsAssets = [
      {'title': 'High-Waist Skinny Jeans', 'price': '\$59.99', 'path': 'assets/images/bottom/download_1.jpg'},
      {'title': 'Utility Cargo Pants', 'price': '\$64.99', 'path': 'assets/images/bottom/download_2.jpg'},
      {'title': 'Flowy Pleated Skirt', 'price': '\$45.99', 'path': 'assets/images/bottom/download_3.jpg'},
      {'title': 'Slim-Fit Chino Shorts', 'price': '\$34.99', 'path': 'assets/images/bottom/download_4.jpg'},
      {'title': 'Sleek Leather Leggings', 'price': '\$79.99', 'path': 'assets/images/bottom/download_5.jpg'},
      {'title': 'Athletic Fleece Joggers', 'price': '\$49.99', 'path': 'assets/images/bottom/download_6.jpg'},
      {'title': 'Retro Flare Jeans', 'price': '\$69.99', 'path': 'assets/images/bottom/download_7.jpg'},
      {'title': 'Classic Mini Skirt', 'price': '\$39.99', 'path': 'assets/images/bottom/download_8.jpeg'},
    ];

    return List.generate(20, (i) {
      final asset = bottomsAssets[i % bottomsAssets.length];
      final suffix = i >= bottomsAssets.length ? ' - Edition ${i ~/ bottomsAssets.length + 1}' : '';
      return Product(
        id: 'bottom_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Comfy bottoms.',
        imagePath: asset['path']!,
        category: 'Bottoms',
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
                  const Text('Bottoms', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('category', isEqualTo: 'Bottoms')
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
