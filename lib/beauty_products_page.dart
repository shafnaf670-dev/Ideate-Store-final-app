import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class BeautyProductsPage extends StatelessWidget {
  const BeautyProductsPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> beautyAssets = [
      {'title': 'Luxury Face Cream', 'price': '\$45.00', 'path': 'assets/images/beuty/download_1.jpg'},
      {'title': 'Nourishing Serum', 'price': '\$65.00', 'path': 'assets/images/beuty/download_2.jpg'},
      {'title': 'Matte Lipstick', 'price': '\$25.00', 'path': 'assets/images/beuty/download_3.jpg'},
      {'title': 'Premium Perfume', 'price': '\$120.00', 'path': 'assets/images/beuty/download_4.jpg'},
      {'title': 'Moisturizing Lotion', 'price': '\$35.00', 'path': 'assets/images/beuty/download_5.jpg'},
      {'title': 'Cleansing Oil', 'price': '\$40.00', 'path': 'assets/images/beuty/download_6.jpg'},
      {'title': 'Face Mask', 'price': '\$15.00', 'path': 'assets/images/beuty/download_7.jpg'},
      {'title': 'Eye Cream', 'price': '\$55.00', 'path': 'assets/images/beuty/download_8.jpg'},
    ];

    return List.generate(20, (i) {
      final asset = beautyAssets[i % beautyAssets.length];
      final suffix = i >= beautyAssets.length ? ' - Edition ${i ~/ beautyAssets.length + 1}' : '';
      return Product(
        id: 'beauty_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Premium beauty products.',
        imagePath: asset['path']!,
        category: 'Beauty',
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
                  const Text('Beauty', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('category', isEqualTo: 'Beauty')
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
