import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product.dart';
import '../product_page.dart';
import '../cart_page.dart';
import '../services/cart_service.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context, 
          MaterialPageRoute(builder: (context) => ProductPage(product: product))
        );
      },
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    image: DecorationImage(
                      image: product.imagePath.startsWith('http') 
                        ? NetworkImage(product.imagePath) as ImageProvider
                        : AssetImage(product.imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: user == null 
                    ? Icon(
                        Icons.favorite_border, 
                        size: 28, 
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black
                      )
                    : StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .collection('favorites')
                            .doc(product.id)
                            .snapshots(),
                        builder: (context, snapshot) {
                          bool isFav = snapshot.hasData && snapshot.data!.exists;
                          return IconButton(
                            icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border, 
                              size: 28, 
                              color: isFav 
                                ? const Color(0xFFD67B48) 
                                : (Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black)
                            ),
                            onPressed: () => _toggleFavorite(context, product, isFav),
                          );
                        },
                      ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () => _addToCart(context, product),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFFD67B48),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add_shopping_cart, 
                        size: 20, 
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(product.title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(product.price, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 14)),
        ],
      ),
    );
  }

  Future<void> _addToCart(BuildContext context, Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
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
  }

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
}
