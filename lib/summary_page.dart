import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/cart_item.dart';
import 'widgets/custom_widgets.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  Widget _buildSummaryItem(CartItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: item.imagePath.startsWith('http')
              ? Image.network(item.imagePath, width: 80, height: 80, fit: BoxFit.cover)
              : Image.asset(item.imagePath, width: 80, height: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 16, color: Colors.black)),
                const SizedBox(height: 4),
                Text('\$${item.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 14, color: Colors.black)),
              ],
            ),
          ),
          Text('Qty    ${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 14, color: Colors.black)),
        ],
      ),
    );
  }

  Widget _buildBillRow(String label, String value, {bool isBold = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontFamily: 'serif', fontSize: 16)),
          Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontFamily: 'serif', fontSize: 16)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: user == null
            ? const Center(child: Text('Please login to see order summary'))
            : StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .collection('cart')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48)));
                  }

                  final cartItems = snapshot.data!.docs
                      .map((doc) => CartItem.fromFirestore(doc.id, doc.data() as Map<String, dynamic>))
                      .toList();

                  double subtotal = cartItems.fold(0, (prev, item) => prev + (item.price * item.quantity));
                  double total = subtotal + 5.0; // Delivery fee

                  return ListView(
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
                                  decoration: const BoxDecoration(color: Color(0xFFD67B48), shape: BoxShape.circle),
                                  child: const Icon(Icons.arrow_back_ios_new, size: 20),
                                ),
                              ),
                            ),
                            const Text('Order Summary', style: TextStyle(fontFamily: 'serif', fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      
                      // Location — dynamic from Firestore
                      StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(user.uid)
                            .snapshots(),
                        builder: (context, userSnap) {
                          String displayText = 'No delivery address set.';

                          if (userSnap.hasData && userSnap.data!.exists) {
                            final data = userSnap.data!.data() as Map<String, dynamic>;
                            final delivery = data['deliveryDetails'] as Map<String, dynamic>?;
                            if (delivery != null) {
                              final name = delivery['name'] ?? '';
                              final phone = delivery['phone'] ?? '';
                              final address = delivery['address'] ?? '';
                              final city = delivery['city'] ?? '';
                              final postal = delivery['postalCode'] ?? '';
                              displayText = '$name $phone\n$address, $city $postal'.trim();
                            } else {
                              final username = data['username'] ?? '';
                              final email = data['email'] ?? '';
                              displayText = username.isNotEmpty ? '$username\n$email' : email;
                            }
                          }

                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
                            child: Row(
                              children: [
                                const Icon(Icons.location_on, color: Color(0xFFD67B48), size: 28),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    displayText,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 15),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      
                      // Items List (Orange Section)
                      if (cartItems.isNotEmpty)
                        Container(
                          color: const Color(0xFFD67B48).withOpacity(0.85),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Column(
                            children: cartItems.map((item) => _buildSummaryItem(item)).toList(),
                          ),
                        ),
                      
                      if (cartItems.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(40.0),
                          child: Center(child: Text('No active order items found.', style: TextStyle(fontFamily: 'serif', fontSize: 18))),
                        ),

                      // Bill Details
                      Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            _buildBillRow('Sub Total (${cartItems.length} items)', '\$${subtotal.toStringAsFixed(2)}'),
                            _buildBillRow('Delivery Fee', '\$5.00'),
                            const Divider(thickness: 1),
                            _buildBillRow('Total', '\$${total.toStringAsFixed(2)}'),
                            const SizedBox(height: 20),
                            _buildBillRow('Order No', 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}', isBold: false),
                            _buildBillRow('Placed On', 'Today, ${TimeOfDay.now().format(context)}', isBold: false),
                            _buildBillRow('Paid by', 'Credit/Debit Card', isBold: false),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  );
                },
              ),
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 2),
    );
  }
}
