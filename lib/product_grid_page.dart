import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'widgets/product_card.dart';

class ProductGridPage extends StatelessWidget {
  final String title;
  final String category;

  const ProductGridPage({super.key, required this.title, required this.category});

  static List<Product> getFallbackProducts(String category) {
    List<Product> all = [
      // Clothes
      Product(id: 'cloth_1', title: 'Fashion Cloth 1', price: '\$50.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_1.jpeg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_1.jpeg']),
      Product(id: 'cloth_2', title: 'Fashion Cloth 2', price: '\$55.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_2.jpeg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_2.jpeg']),
      Product(id: 'cloth_3', title: 'Fashion Cloth 3', price: '\$60.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_3.jpeg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_3.jpeg']),
      Product(id: 'cloth_4', title: 'Fashion Cloth 4', price: '\$65.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_4.jpeg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_4.jpeg']),
      Product(id: 'cloth_5', title: 'Fashion Cloth 5', price: '\$70.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_5.jpeg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_5.jpeg']),
      Product(id: 'cloth_6', title: 'Fashion Cloth 6', price: '\$75.00', description: 'Premium quality clothing item.', imagePath: 'assets/images/clothes/download_6.jpg', category: 'Clothes', stock: 10, sold: 5, thumbnails: ['assets/images/clothes/download_6.jpg']),
      
      // Tops
      Product(id: 'top_1', title: 'Chic Crop Top', price: '\$29.99', description: 'Premium top.', imagePath: 'assets/images/top/download_1.jpg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_1.jpg']),
      Product(id: 'top_2', title: 'Elegant Silk Blouse', price: '\$49.99', description: 'Premium top.', imagePath: 'assets/images/top/download_2.jpg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_2.jpg']),
      Product(id: 'top_3', title: 'Urban Graphic Tee', price: '\$24.99', description: 'Premium top.', imagePath: 'assets/images/top/download_3.jpg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_3.jpg']),
      Product(id: 'top_4', title: 'Classic Linen Shirt', price: '\$39.99', description: 'Premium top.', imagePath: 'assets/images/top/download_4.jpg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_4.jpg']),
      Product(id: 'top_5', title: 'Premium Oversized Hoodie', price: '\$54.99', description: 'Premium top.', imagePath: 'assets/images/top/download_5.jpeg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_5.jpeg']),
      Product(id: 'top_6', title: 'Basic Ribbed Tank', price: '\$19.99', description: 'Premium top.', imagePath: 'assets/images/top/download_6.jpeg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_6.jpeg']),
      Product(id: 'top_7', title: 'Cozy Wool Sweater', price: '\$59.99', description: 'Premium top.', imagePath: 'assets/images/top/download_7.jpeg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_7.jpeg']),
      Product(id: 'top_8', title: 'Vintage Denim Shirt', price: '\$44.99', description: 'Premium top.', imagePath: 'assets/images/top/download_8.jpg', category: 'Tops', stock: 10, sold: 5, thumbnails: ['assets/images/top/download_8.jpg']),

      // Bottoms
      Product(id: 'bottom_1', title: 'High-Waist Skinny Jeans', price: '\$59.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_1.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_1.jpg']),
      Product(id: 'bottom_2', title: 'Utility Cargo Pants', price: '\$64.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_2.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_2.jpg']),
      Product(id: 'bottom_3', title: 'Flowy Pleated Skirt', price: '\$45.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_3.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_3.jpg']),
      Product(id: 'bottom_4', title: 'Slim-Fit Chino Shorts', price: '\$34.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_4.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_4.jpg']),
      Product(id: 'bottom_5', title: 'Sleek Leather Leggings', price: '\$79.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_5.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_5.jpg']),
      Product(id: 'bottom_6', title: 'Athletic Fleece Joggers', price: '\$49.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_6.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_6.jpg']),
      Product(id: 'bottom_7', title: 'Retro Flare Jeans', price: '\$69.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_7.jpg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_7.jpg']),
      Product(id: 'bottom_8', title: 'Classic Mini Skirt', price: '\$39.99', description: 'Comfy pants.', imagePath: 'assets/images/bottom/download_8.jpeg', category: 'Bottoms', stock: 10, sold: 5, thumbnails: ['assets/images/bottom/download_8.jpeg']),

      // Shoes
      Product(id: 'shoe_1', title: 'Minimalist White Sneakers', price: '\$89.99', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_1.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_1.jpg']),
      Product(id: 'shoe_2', title: 'Genuine Leather Boots', price: '\$129.99', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_2.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_2.jpg']),
      Product(id: 'shoe_3', title: 'Pro Performance Runners', price: '\$99.99', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_3.jpeg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_3.jpeg']),
      Product(id: 'shoe_4', title: 'Classic Suede Loafers', price: '\$110.00', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_4.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_4.jpg']),
      Product(id: 'shoe_5', title: 'Stiletto High Heels', price: '\$145.00', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_5.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_5.jpg']),
      Product(id: 'shoe_6', title: 'Casual Leather Sandals', price: '\$45.00', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_6.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_6.jpg']),
      Product(id: 'shoe_7', title: 'Comfort Slip-on Shoes', price: '\$55.00', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_7.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_7.jpg']),
      Product(id: 'shoe_8', title: 'Rugged Combat Boots', price: '\$135.00', description: 'Stylish footwear.', imagePath: 'assets/images/shoes/download_8.jpg', category: 'Shoes', stock: 10, sold: 5, thumbnails: ['assets/images/shoes/download_8.jpg']),

      // All
      Product(id: 'all_1', title: 'Floral Summer Dress', price: '\$75.00', description: 'Trend item.', imagePath: 'assets/images/all/download_1.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_1.jpg']),
      Product(id: 'all_2', title: 'Classic Trench Coat', price: '\$180.00', description: 'Trend item.', imagePath: 'assets/images/all/download_2.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_2.jpg']),
      Product(id: 'all_3', title: 'Royal Velvet Blazer', price: '\$120.00', description: 'Trend item.', imagePath: 'assets/images/all/download_3.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_3.jpg']),
      Product(id: 'all_4', title: 'Soft Knitted Cardigan', price: '\$65.00', description: 'Trend item.', imagePath: 'assets/images/all/download_4.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_4.jpg']),
      Product(id: 'all_5', title: 'Evening Party Gown', price: '\$250.00', description: 'Trend item.', imagePath: 'assets/images/all/download_5.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_5.jpg']),
      Product(id: 'all_6', title: 'Sporty Windbreaker', price: '\$85.00', description: 'Trend item.', imagePath: 'assets/images/all/download_6.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_6.jpg']),
      Product(id: 'all_7', title: 'Luxury Pajama Set', price: '\$50.00', description: 'Trend item.', imagePath: 'assets/images/all/download_7.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_7.jpg']),
      Product(id: 'all_8', title: 'Modern One-Piece Swimsuit', price: '\$60.00', description: 'Trend item.', imagePath: 'assets/images/all/download_8.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_8.jpg']),
      Product(id: 'all_9', title: 'Cashmere Winter Scarf', price: '\$25.00', description: 'Trend item.', imagePath: 'assets/images/all/download_9.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_9.jpg']),
      Product(id: 'all_10', title: 'Wool Knit Beanie', price: '\$20.00', description: 'Trend item.', imagePath: 'assets/images/all/download_10.jpg', category: 'All', stock: 10, sold: 5, thumbnails: ['assets/images/all/download_10.jpg']),
      
      // Bags
      Product(id: 'bag_1', title: 'Luxury Bag 1', price: '\$135.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_1.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_1.jpg']),
      Product(id: 'bag_2', title: 'Luxury Bag 2', price: '\$150.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_2.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_2.jpg']),
      Product(id: 'bag_3', title: 'Luxury Bag 3', price: '\$165.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_3.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_3.jpg']),
      Product(id: 'bag_4', title: 'Luxury Bag 4', price: '\$180.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_4.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_4.jpg']),
      Product(id: 'bag_5', title: 'Luxury Bag 5', price: '\$195.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_5.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_5.jpg']),
      Product(id: 'bag_6', title: 'Luxury Bag 6', price: '\$210.00', description: 'Designer bag.', imagePath: 'assets/images/bages/download_6.jpg', category: 'Bags', stock: 10, sold: 5, thumbnails: ['assets/images/bages/download_6.jpg']),
      
      // Beauty
      Product(id: 'beauty_1', title: 'Beauty Product 1', price: '\$38.00', description: 'Beauty care.', imagePath: 'assets/images/product/download_1.png', category: 'Beauty', stock: 10, sold: 5, thumbnails: ['assets/images/product/download_1.png']),
      Product(id: 'beauty_2', title: 'Beauty Product 2', price: '\$46.00', description: 'Beauty care.', imagePath: 'assets/images/product/download_2.jpeg', category: 'Beauty', stock: 10, sold: 5, thumbnails: ['assets/images/product/download_2.jpeg']),
      Product(id: 'beauty_3', title: 'Beauty Product 3', price: '\$54.00', description: 'Beauty care.', imagePath: 'assets/images/product/download_3.jpeg', category: 'Beauty', stock: 10, sold: 5, thumbnails: ['assets/images/product/download_3.jpeg']),
      Product(id: 'beauty_4', title: 'Beauty Product 4', price: '\$62.00', description: 'Beauty care.', imagePath: 'assets/images/product/download_4.jpeg', category: 'Beauty', stock: 10, sold: 5, thumbnails: ['assets/images/product/download_4.jpeg']),
      Product(id: 'beauty_5', title: 'Beauty Product 5', price: '\$70.00', description: 'Beauty care.', imagePath: 'assets/images/product/download_5.jpeg', category: 'Beauty', stock: 10, sold: 5, thumbnails: ['assets/images/product/download_5.jpeg']),
    ];

    if (category == 'All' || category == 'Shopping') return all;
    String searchCat = category;
    if (category == 'Bags') searchCat = 'Bags';
    if (category == 'Beauty Products') searchCat = 'Beauty';
    
    return all.where((p) => p.category.toLowerCase() == searchCat.toLowerCase()).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const StatusBarMockup(),
            
            // Header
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
                        decoration: const BoxDecoration(
                          color: Color(0xFFD67B48),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new, 
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
                          size: 20
                        ),
                      ),
                    ),
                  ),
                  Text(title, style: const TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
                  Align(
                    alignment: Alignment.centerRight, 
                    child: Icon(
                      Icons.search_outlined, 
                      size: 30,
                      color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                    )
                  ),
                ],
              ),
            ),
            
            // Firestore Grid
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: category == 'All' 
                    ? FirebaseFirestore.instance.collection('products').snapshots()
                    : FirebaseFirestore.instance.collection('products').where('category', isEqualTo: category).snapshots(),
                builder: (context, snapshot) {
                  List<Product> displayProducts = [];

                  if (snapshot.hasError && snapshot.error.toString().contains('permission-denied')) {
                    displayProducts = getFallbackProducts(category);
                  } else if (snapshot.hasData) {
                    displayProducts = snapshot.data!.docs.map((doc) => Product.fromFirestore(doc)).toList();
                  }

                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasError) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48)));
                  }

                  if (displayProducts.isEmpty && !snapshot.hasError) {
                    return Center(child: Text('No $title available yet.', style: const TextStyle(fontFamily: 'serif', fontSize: 18)));
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.65,
                    ),
                    itemCount: displayProducts.length,
                    itemBuilder: (context, index) {
                      return ProductCard(product: displayProducts[index]);
                    },
                  );
                },
              ),
            ),
            
            CustomBottomNav(),
          ],
        ),
      ),
    );
  }
}
