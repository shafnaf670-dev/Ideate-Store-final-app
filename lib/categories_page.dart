import 'package:flutter/material.dart';
import 'clothes_page.dart';
import 'shoes_page.dart';
import 'bags_page.dart';
import 'beauty_products_page.dart';
import 'widgets/custom_widgets.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  Widget _buildCategoryCard(BuildContext context, String label, String imagePath) {
    return GestureDetector(
      onTap: () {
        Widget page;
        switch (label) {
          case 'Clothes': page = const ClothesPage(); break;
          case 'Shoes': page = const ShoesPage(); break;
          case 'Bags': page = const BagsPage(); break;
          case 'Jewelries': 
          case 'Beauty products': page = const BeautyProductsPage(); break;
          default: page = const ClothesPage();
        }
        Navigator.push(context, MaterialPageRoute(builder: (context) => page));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontFamily: 'serif',
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black54,
                  blurRadius: 10,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Status bar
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
                        child: Icon(
                          Icons.arrow_back_ios_new, 
                          color: Theme.of(context).brightness == Brightness.dark ? Colors.white : Colors.black, 
                          size: 20
                        ),
                      ),
                    ),
                  ),
                  const Text('Categories', style: TextStyle(fontFamily: 'serif', fontSize: 28, fontWeight: FontWeight.bold)),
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
            
            // List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildCategoryCard(context, 'Clothes', 'assets/images/categories/download_1.jpeg'),
                  _buildCategoryCard(context, 'Shoes', 'assets/images/categories/download_2.jpeg'),
                  _buildCategoryCard(context, 'Bags', 'assets/images/categories/download_3.jpeg'),
                  _buildCategoryCard(context, 'Beauty products', 'assets/images/categories/download_4.jpeg'),
                ],
              ),
            ),
            
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(),
    );
  }
}
