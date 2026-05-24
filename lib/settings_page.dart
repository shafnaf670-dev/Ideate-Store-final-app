import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main.dart';
import 'db_helper.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif')),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Dark Mode Toggle
          ListTile(
            title: const Text('Dark Mode', style: TextStyle(fontSize: 18, fontFamily: 'serif')),
            trailing: Switch(
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.toggleTheme();
              },
              activeColor: const Color(0xFFD67B48),
            ),
          ),
          const Divider(),
          
          // Database Sync
          ListTile(
            title: const Text('Sync Products with Firestore', style: TextStyle(fontSize: 18, fontFamily: 'serif')),
            subtitle: const Text('Updates database with latest local images'),
            trailing: const Icon(Icons.sync),
            onTap: () async {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48))),
              );
              
              await DbHelper.populateProducts();
              
              if (context.mounted) {
                Navigator.pop(context); // Close loading
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Database Synced Successfully!')),
                );
              }
            },
          ),
          const Divider(),
          
          // Account
          ListTile(
            title: const Text('Account Details', style: TextStyle(fontSize: 18, fontFamily: 'serif')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
          const Divider(),
          
          // Help
          ListTile(
            title: const Text('Help & Support', style: TextStyle(fontSize: 18, fontFamily: 'serif')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}
