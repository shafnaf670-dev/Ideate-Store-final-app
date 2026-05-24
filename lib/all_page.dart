import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class AllPage extends StatelessWidget {
  const AllPage({super.key});

  List<Product> getFallbackProducts() {
    final List<Map<String, String>> allAssets = [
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
    ];

    return List.generate(20, (i) {
      final asset = allAssets[i % allAssets.length];
      final suffix = i >= allAssets.length ? ' - Edition ${i ~/ allAssets.length + 1}' : '';
      return Product(
        id: 'all_$i',
        title: '${asset['title']}$suffix',
        price: asset['price']!,
        description: 'Premium collection.',
        imagePath: asset['path']!,
        category: 'All',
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
                  const Text('All Products', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('products')
                    .snapshots(), // Show all products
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
