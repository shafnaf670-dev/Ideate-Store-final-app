import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_page.dart';
import 'models/product.dart';
import 'widgets/custom_widgets.dart';
import 'cart_page.dart';
import 'services/cart_service.dart';

class ProductPage extends StatelessWidget {
  final Product product;
  const ProductPage({super.key, required this.product});

  Future<void> _toggleFavorite(BuildContext context, Product product, bool isFav) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(product.id);

    if (isFav) {
      await docRef.delete();
    } else {
      await docRef.set({
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'description': product.description,
        'imagePath': product.imagePath,
        'category': product.category,
        'stock': product.stock,
        'sold': product.sold,
        'thumbnails': product.thumbnails,
      });
    }

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isFav ? 'Removed from Favorites' : 'Added to Favorites!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color subTextColor = isDark ? Colors.white70 : Colors.black87;
    final Color pillColor = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE0E0E0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusBarMockup(),
              const SizedBox(height: 20),

              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Color(0xFFD67B48), shape: BoxShape.circle),
                      child: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
                    ),
                  ),
                  Row(
                    children: [
                      user == null
                        ? Icon(Icons.favorite_border, size: 30, color: textColor)
                        : StreamBuilder<DocumentSnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('users').doc(user.uid)
                                .collection('favorites').doc(product.id).snapshots(),
                            builder: (context, snapshot) {
                              bool isFav = snapshot.hasData && snapshot.data!.exists;
                              return IconButton(
                                icon: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  size: 30,
                                  color: isFav ? const Color(0xFFD67B48) : textColor,
                                ),
                                onPressed: () => _toggleFavorite(context, product, isFav),
                              );
                            },
                          ),
                      Icon(Icons.search_outlined, size: 30, color: textColor),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Main Image & Size
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(30)),
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Text('S', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                        const SizedBox(height: 24),
                        Text('M', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                        const SizedBox(height: 24),
                        Container(
                          width: 40, height: 40,
                          decoration: const BoxDecoration(color: Color(0xFFD67B48), shape: BoxShape.circle),
                          child: Center(child: Text('L', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor))),
                        ),
                        const SizedBox(height: 24),
                        Text('XL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: product.imagePath.startsWith('http')
                        ? Image.network(product.imagePath, fit: BoxFit.cover, height: 300)
                        : Image.asset(product.imagePath, fit: BoxFit.cover, height: 300),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Thumbnails
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: product.thumbnails.isEmpty
                  ? [const SizedBox.shrink()]
                  : product.thumbnails.map((path) => _buildThumb(path)).toList(),
              ),
              const SizedBox(height: 20),

              // Details
              Text(product.title, style: TextStyle(fontFamily: 'serif', fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 4),
              Text('Price : ${product.price}', style: TextStyle(fontFamily: 'serif', fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  style: TextStyle(fontFamily: 'serif', fontSize: 14, color: subTextColor),
                  children: [
                    TextSpan(text: 'Description: ', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
                    TextSpan(text: product.description),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pills
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(20)),
                    child: Text('${product.stock} Pair left', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', color: textColor)),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: pillColor, borderRadius: BorderRadius.circular(20)),
                    child: Text('Sold ${product.sold}', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', color: textColor)),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Color swatches
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _colorBox(const Color(0xFF3F51B5)),
                  _colorBox(const Color(0xFF9C27B0)),
                  _colorBox(const Color(0xFFD32F2F)),
                  _colorBox(const Color(0xFF795548)),
                  _colorBox(const Color(0xFFCDDC39)),
                ],
              ),
              const SizedBox(height: 30),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final u = FirebaseAuth.instance.currentUser;
                        if (u == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please login to add items to cart')),
                          );
                          return;
                        }
                        try {
                          await CartService.addToCart(product);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${product.title} added to cart!', style: const TextStyle(fontFamily: 'serif')),
                                action: SnackBarAction(
                                  label: 'View Cart',
                                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())),
                                ),
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFD9D9D9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text('Add to Cart', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontFamily: 'serif')),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentPage())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD67B48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Buy Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'serif')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumb(String path) {
    return Container(
      width: 70, height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: path.startsWith('http') ? NetworkImage(path) as ImageProvider : AssetImage(path),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _colorBox(Color color) {
    return Container(
      width: 30, height: 30,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
