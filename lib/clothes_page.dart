import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class ClothesPage extends StatelessWidget {
  const ClothesPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> clothesAssets = [
      {'title': 'Casual Cotton Tee', 'price': '\$25.00', 'path': 'assets/images/clothes/download_1.jpeg'},
      {'title': 'Denim Jacket', 'price': '\$85.00', 'path': 'assets/images/clothes/download_2.jpeg'},
      {'title': 'Summer Sundress', 'price': '\$55.00', 'path': 'assets/images/clothes/download_3.jpeg'},
      {'title': 'Formal Trousers', 'price': '\$65.00', 'path': 'assets/images/clothes/download_4.jpeg'},
      {'title': 'Knit Cardigan', 'price': '\$45.00', 'path': 'assets/images/clothes/download_5.jpeg'},
      {'title': 'Winter Overcoat', 'price': '\$150.00', 'path': 'assets/images/clothes/download_6.jpg'},
    ];

    return List.generate(20, (i) {
      final asset = clothesAssets[i % clothesAssets.length];
      final suffix = i >= clothesAssets.length ? ' - Edition ${i ~/ clothesAssets.length + 1}' : '';
      return Product(
        id: 'cloth_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Quality clothes.',
        imagePath: asset['path']!,
        category: 'Clothes',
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
                  const Text('Clothes', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .where('category', isEqualTo: 'Clothes')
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
