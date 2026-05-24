import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

/// Centralised Firestore cart operations.
/// All methods are static — call from anywhere without instantiation.
class CartService {
  static CollectionReference<Map<String, dynamic>>? _cartRef() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('cart');
  }

  // ────────────────────────────────────────────────
  // READ
  // ────────────────────────────────────────────────

  /// Stream of all cart items for the current user.
  static Stream<List<CartItem>> cartStream() {
    final ref = _cartRef();
    if (ref == null) return const Stream.empty();
    return ref.snapshots().map((snap) => snap.docs
        .map((doc) => CartItem.fromFirestore(doc.id, doc.data()))
        .toList());
  }

  /// Stream that emits the total number of distinct items in cart.
  static Stream<int> cartCountStream() {
    return cartStream().map((items) => items.length);
  }

  // ────────────────────────────────────────────────
  // WRITE
  // ────────────────────────────────────────────────

  /// Add a product to cart, or increment its quantity by [qty] if already present.
  static Future<void> addToCart(Product product, {int qty = 1}) async {
    final ref = _cartRef();
    if (ref == null) throw Exception('Not logged in');

    final docRef = ref.doc(product.id);
    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.update({'quantity': FieldValue.increment(qty)});
    } else {
      final priceValue =
          double.tryParse(product.price.replaceAll(RegExp(r'[^0-9.]'), '')) ??
              0.0;
      await docRef.set({
        'productId': product.id,
        'title': product.title,
        'price': priceValue,
        'imagePath': product.imagePath,
        'quantity': qty,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Change the quantity of a cart item by [delta] (+1 or -1).
  /// Removes the document when quantity reaches 0.
  static Future<void> updateQuantity(String itemId, int delta) async {
    final ref = _cartRef();
    if (ref == null) return;

    final docRef = ref.doc(itemId);
    final doc = await docRef.get();
    if (!doc.exists) return;

    final int newQty = ((doc.data()?['quantity'] ?? 1) as int) + delta;
    if (newQty > 0) {
      await docRef.update({'quantity': newQty});
    } else {
      await docRef.delete();
    }
  }

  /// Remove a specific item completely.
  static Future<void> removeItem(String itemId) async {
    final ref = _cartRef();
    if (ref == null) return;
    await ref.doc(itemId).delete();
  }

  /// Remove all items from cart (e.g. after successful order placement).
  static Future<void> clearCart() async {
    final ref = _cartRef();
    if (ref == null) return;
    final snap = await ref.get();
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
