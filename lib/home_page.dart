import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'search_page.dart';
import 'categories_page.dart';
import 'product_grid_page.dart';
import 'settings_page.dart';
import 'tops_page.dart';
import 'bottoms_page.dart';
import 'shoes_page.dart';
import 'all_page.dart';
import 'cart_page.dart';
import 'services/cart_service.dart';
import 'widgets/custom_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _checkAndCreateProfile();
  }

  Future<void> _checkAndCreateProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!doc.exists) {
          debugPrint('Profile missing on Home, healing...');
          await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'username': user.displayName ?? 'User',
            'email': user.email ?? '',
            'createdAt': FieldValue.serverTimestamp(),
          });
          debugPrint('Profile healed');
          if (mounted) setState(() {}); // Refresh to show name
        }
      } catch (e) {
        debugPrint('Profile healing failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color brandOrange = Color(0xFFD67B48);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                // Custom Status Bar Mockup
                const StatusBarMockup(),
                const SizedBox(height: 20),

                // Header with Back Button and Logo
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        // In a real app this might go back, but for Home let's just make it look right
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Back pressed")));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD67B48).withOpacity(0.7),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new,
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                          size: 22,
                        ),
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(
                          Icons.wb_sunny_outlined, // Custom sun icon
                          color: brandOrange,
                          size: 36,
                        ),
                        const Text(
                          'IdeateStore',
                          style: TextStyle(
                            color: brandOrange,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'serif',
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Live cart badge
                        StreamBuilder<int>(
                          stream: CartService.cartCountStream(),
                          builder: (context, snap) {
                            final count = snap.data ?? 0;
                            return GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD67B48).withValues(alpha: 0.7),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.shopping_cart_outlined,
                                      color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                                      size: 22,
                                    ),
                                  ),
                                  if (count > 0)
                                    Positioned(
                                      top: -4,
                                      right: -4,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                        child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 10),
                        // Settings
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsPage())),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD67B48).withValues(alpha: 0.7),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.settings,
                              color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
                              size: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                // Headline
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Be unique',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'serif',
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'With your own style',
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'serif',
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),

                // Search Bar
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const SearchPage()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: brandOrange,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.search, color: Colors.black, size: 26),
                        SizedBox(width: 15),
                        Expanded(
                          child: Text(
                            'Search your style',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 18,
                              fontFamily: 'serif',
                            ),
                          ),
                        ),
                        Icon(Icons.mic_none, color: Colors.black, size: 26),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // Category Buttons Row
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryButton(context, 'All'),
                      _buildCategoryButton(context, 'Tops'),
                      _buildCategoryButton(context, 'Bottoms'),
                      _buildCategoryButton(context, 'Shoes'),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // New Arrival Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'New Arrival',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'serif',
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AllPage(),
                          ),
                        );
                      },
                      child: Text(
                        'see all',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white70 : Colors.black54,
                          fontSize: 16,
                          fontFamily: 'serif',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // Mockup Grid Row 1
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllPage())),
                        child: _buildMockupProduct(context, 'assets/images/home/download_1.jpeg'),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllPage())),
                        child: _buildMockupProduct(context, 'assets/images/home/download_2.jpeg'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Categories Button (Centered between rows)
                Center(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CategoriesPage()),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                      decoration: BoxDecoration(
                        color: brandOrange,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'Categories',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              fontFamily: 'serif',
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward, color: Colors.black, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Mockup Grid Row 2
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllPage())),
                        child: _buildMockupProduct(context, 'assets/images/home/download_3.jpeg'),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AllPage())),
                        child: _buildMockupProduct(context, 'assets/images/home/download_4.jpeg'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(currentIndex: 0),
    );
  }

  Widget _buildCategoryButton(BuildContext context, String title) {
    return GestureDetector(
      onTap: () {
        Widget targetPage;
        switch (title) {
          case 'Tops': targetPage = const TopsPage(); break;
          case 'Bottoms': targetPage = const BottomsPage(); break;
          case 'Shoes': targetPage = const ShoesPage(); break;
          case 'All': targetPage = const AllPage(); break;
          default: targetPage = ProductGridPage(title: title, category: title);
        }
        Navigator.push(context, MaterialPageRoute(builder: (context) => targetPage));
      },
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD67B48).withOpacity(0.3)),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'serif',
            fontSize: 16,
            color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _buildMockupProduct(BuildContext context, String assetPath) {
    return Container(
      height: 260,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        image: DecorationImage(
          image: AssetImage(assetPath),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}


