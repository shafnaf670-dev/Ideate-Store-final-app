import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_page.dart';
import 'summary_page.dart';
import 'first_page.dart';
import 'widgets/custom_widgets.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  /// Returns the initials from a display name, e.g. "John Doe" → "JD"
  String _getInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _showFeedbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Give Feedback', style: TextStyle(fontFamily: 'serif', fontWeight: FontWeight.bold)),
          content: const TextField(
            decoration: InputDecoration(hintText: 'Enter your feedback here...'),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback Submitted!')));
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD67B48)),
              child: const Text('Submit', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildButton(BuildContext context, String title, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFD9BDB0), Color(0xFFD67B48)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Center(
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 18)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const StatusBarMockup(),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Align(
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
            ),

            // Dynamic Profile Info from Firestore
            const SizedBox(height: 20),
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                String name = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
                String email = FirebaseAuth.instance.currentUser?.email ?? 'email@example.com';

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  name = data?['username'] ?? name;
                  email = data?['email'] ?? email;
                }

                final String initials = _getInitials(name);

                return Column(
                  children: [
                    // Avatar circle with user initials
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFFD67B48), Color(0xFFB85C30)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFD67B48).withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name,
                      style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 20, color: textColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(fontFamily: 'serif', fontSize: 15, color: isDark ? Colors.white60 : Colors.black54),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 30),

            // Action Buttons
            _buildButton(context, 'Feedback', () => _showFeedbackDialog(context)),
            _buildButton(context, 'Payment', () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const PaymentPage()));
            }),
            _buildButton(context, 'Order Summary', () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SummaryPage()));
            }),
            _buildButton(context, 'Logout', () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const FirstPage()),
                  (route) => false,
                );
              }
            }),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 2),
    );
  }
}
