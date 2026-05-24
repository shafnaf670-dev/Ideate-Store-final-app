import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'delivery_details_page.dart';
import 'models/cart_item.dart';
import 'services/cart_service.dart';
import 'widgets/custom_widgets.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const StatusBarMockup(),
            // ── Header ──────────────────────────────────────────────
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
                        child: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
                      ),
                    ),
                  ),
                  Text('My Cart', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold, color: textColor)),
                  // Clear-all button
                  Align(
                    alignment: Alignment.centerRight,
                    child: uid == null
                        ? const SizedBox.shrink()
                        : StreamBuilder<List<CartItem>>(
                            stream: CartService.cartStream(),
                            builder: (context, snap) {
                              if (!snap.hasData || snap.data!.isEmpty) return const SizedBox.shrink();
                              return TextButton.icon(
                                onPressed: () => _confirmClear(context),
                                icon: Icon(Icons.delete_sweep_outlined, color: Colors.redAccent, size: 20),
                                label: Text('Clear', style: TextStyle(color: Colors.redAccent, fontFamily: 'serif', fontSize: 14)),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // ── Cart content ─────────────────────────────────────────
            Expanded(
              child: uid == null
                  ? _emptyState('Please login to view your cart', Icons.lock_outline, textColor)
                  : StreamBuilder<List<CartItem>>(
                      stream: CartService.cartStream(),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}', style: TextStyle(color: textColor)));
                        }
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48)));
                        }

                        final cartItems = snapshot.data ?? [];

                        if (cartItems.isEmpty) {
                          return _emptyState('Your cart is empty', Icons.shopping_bag_outlined, textColor);
                        }

                        final double subtotal = cartItems.fold(0, (p, item) => p + (item.price * item.quantity));
                        final int totalQty = cartItems.fold(0, (p, item) => p + item.quantity);
                        const double deliveryFee = 5.00;
                        const double discountRate = 0.10;
                        final double discount = subtotal * discountRate;
                        final double total = subtotal + deliveryFee - discount;

                        return Column(
                          children: [
                            // ── Item list ──────────────────────────
                            Expanded(
                              child: ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: cartItems.length,
                                itemBuilder: (context, index) {
                                  final item = cartItems[index];
                                  return _CartItemCard(item: item, textColor: textColor, isDark: isDark);
                                },
                              ),
                            ),

                            // ── Summary panel ───────────────────────
                            Container(
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, -4))],
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                              ),
                              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Drag handle
                                  Container(width: 40, height: 4, decoration: BoxDecoration(color: isDark ? Colors.white24 : Colors.black12, borderRadius: BorderRadius.circular(2))),
                                  const SizedBox(height: 16),
                                  _summaryRow('Sub Total ($totalQty items)', '\$${subtotal.toStringAsFixed(2)}', textColor),
                                  const SizedBox(height: 8),
                                  _summaryRow('Delivery Fee', '\$${deliveryFee.toStringAsFixed(2)}', textColor),
                                  const SizedBox(height: 8),
                                  _summaryRow('Discount (10%)', '-\$${discount.toStringAsFixed(2)}', Colors.green),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 10),
                                    child: Divider(),
                                  ),
                                  _summaryRow('Total', '\$${total.toStringAsFixed(2)}', const Color(0xFFD67B48), bold: true, fontSize: 18),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 52,
                                    child: ElevatedButton.icon(
                                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeliveryDetailsPage())),
                                      icon: const Icon(Icons.arrow_forward, color: Colors.black),
                                      label: const Text('Proceed to Checkout', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 18)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFD67B48),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

  Widget _emptyState(String message, IconData icon, Color textColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: textColor.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(fontFamily: 'serif', fontSize: 18, color: textColor.withValues(alpha: 0.5))),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, Color valueColor, {bool bold = false, double fontSize = 15}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontFamily: 'serif', fontSize: fontSize)),
        Text(value, style: TextStyle(fontFamily: 'serif', fontSize: fontSize, fontWeight: bold ? FontWeight.bold : FontWeight.w600, color: valueColor)),
      ],
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear Cart', style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold)),
        content: const Text('Remove all items from your cart?', style: TextStyle(fontFamily: 'serif')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await CartService.clearCart();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cart cleared')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Individual cart item card with swipe-to-delete
// ─────────────────────────────────────────────────────────────────────────────

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final Color textColor;
  final bool isDark;

  const _CartItemCard({required this.item, required this.textColor, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
      ),
      onDismissed: (_) => _removeWithUndo(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2A2A2A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))],
          border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            // Product image
            ClipRRect(
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
              child: item.imagePath.startsWith('http')
                  ? Image.network(item.imagePath, width: 100, height: 110, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imageFallback())
                  : Image.asset(item.imagePath, width: 100, height: 110, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _imageFallback()),
            ),
            const SizedBox(width: 12),

            // Details
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 15, color: textColor), maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 6),
                    Text('\$${item.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 14, color: Color(0xFFD67B48))),
                    const SizedBox(height: 10),
                    // Quantity stepper
                    Row(
                      children: [
                        _stepBtn(context, '-', () => CartService.updateQuantity(item.id, -1)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'serif', color: textColor)),
                        ),
                        _stepBtn(context, '+', () => CartService.updateQuantity(item.id, 1)),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Delete button
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.redAccent, size: 22),
                onPressed: () => _removeWithUndo(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _removeWithUndo(BuildContext context) async {
    // Optimistically remove
    await CartService.removeItem(item.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${item.title} removed', style: const TextStyle(fontFamily: 'serif')),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              // Re-add with original quantity
              final ref = FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .collection('cart')
                  .doc(item.id);
              await ref.set({
                'productId': item.productId,
                'title': item.title,
                'price': item.price,
                'imagePath': item.imagePath,
                'quantity': item.quantity,
              });
            },
          ),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  Widget _stepBtn(BuildContext context, String label, VoidCallback onTap) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFF0F0F0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: isDark ? Colors.white : Colors.black)),
        ),
      ),
    );
  }

  Widget _imageFallback() {
    return Container(
      width: 100, height: 110,
      color: const Color(0xFFD67B48).withValues(alpha: 0.2),
      child: const Icon(Icons.image_not_supported, color: Color(0xFFD67B48)),
    );
  }
}
