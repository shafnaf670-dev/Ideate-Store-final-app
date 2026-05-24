import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class ShoesPage extends StatelessWidget {
  const ShoesPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> shoesAssets = [
      {'title': 'Minimalist White Sneakers', 'price': '\$89.99', 'path': 'assets/images/shoes/download_1.jpg'},
      {'title': 'Genuine Leather Boots', 'price': '\$129.99', 'path': 'assets/images/shoes/download_2.jpg'},
      {'title': 'Pro Performance Runners', 'price': '\$99.99', 'path': 'assets/images/shoes/download_3.jpeg'},
      {'title': 'Classic Suede Loafers', 'price': '\$110.00', 'path': 'assets/images/shoes/download_4.jpg'},
      {'title': 'Stiletto High Heels', 'price': '\$145.00', 'path': 'assets/images/shoes/download_5.jpg'},
      {'title': 'Casual Leather Sandals', 'price': '\$45.00', 'path': 'assets/images/shoes/download_6.jpg'},
      {'title': 'Comfort Slip-on Shoes', 'price': '\$55.00', 'path': 'assets/images/shoes/download_7.jpg'},
      {'title': 'Rugged Combat Boots', 'price': '\$135.00', 'path': 'assets/images/shoes/download_8.jpg'},
    ];

    return List.generate(20, (i) {
      final asset = shoesAssets[i % shoesAssets.length];
      final suffix = i >= shoesAssets.length ? ' - Edition ${i ~/ shoesAssets.length + 1}' : '';
      return Product(
        id: 'shoe_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Stylish shoes.',
        imagePath: asset['path']!,
        category: 'Shoes',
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
                  const Text('Shoes', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('category', isEqualTo: 'Shoes')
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
