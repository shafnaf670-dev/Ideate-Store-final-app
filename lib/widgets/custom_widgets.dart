import 'package:flutter/material.dart';
import '../home_page.dart';
import '../favorites_page.dart';
import '../profile_page.dart';

class StatusBarMockup extends StatelessWidget {
  const StatusBarMockup({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color contentColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: const EdgeInsets.only(left: 20.0, right: 20.0, top: 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('9:41', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: contentColor)),
          Row(
            children: [
              Icon(Icons.signal_cellular_4_bar, size: 18, color: contentColor),
              const SizedBox(width: 6),
              Icon(Icons.wifi, size: 18, color: contentColor),
              const SizedBox(width: 6),
              Icon(Icons.battery_full, size: 18, color: contentColor),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  const CustomBottomNav({super.key, this.currentIndex = -1});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 30),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _navItem(context, Icons.home_outlined, Icons.home, 0, () {
            if (currentIndex != 0) {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const HomePage()), (route) => false);
            }
          }),
          _navItem(context, Icons.favorite_border, Icons.favorite, 1, () {
            if (currentIndex != 1) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritesPage()));
            }
          }),
          _navItem(context, Icons.person_outline, Icons.person, 2, () {
            if (currentIndex != 2) {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
            }
          }),
        ],
      ),
    );
  }

  Widget _navItem(BuildContext context, IconData icon, IconData activeIcon, int index, VoidCallback onTap) {
    bool isActive = currentIndex == index;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        isActive ? activeIcon : icon,
        size: 36,
        color: isActive ? const Color(0xFFD67B48) : (isDark ? Colors.white70 : Colors.black87),
      ),
    );
  }
}
