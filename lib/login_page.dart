import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint('Attempting login for: ${_emailController.text.trim()}');
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      
      debugPrint('Login success: ${userCredential.user?.uid}');

      if (userCredential.user != null) {
        try {
          debugPrint('Attempting to update lastLogin in Firestore...');
          await FirebaseFirestore.instance.collection('users').doc(userCredential.user!.uid).set({
            'lastLogin': FieldValue.serverTimestamp(),
            'email': userCredential.user!.email,
          }, SetOptions(merge: true));
          debugPrint('Firestore update success');
        } catch (firestoreError) {
          debugPrint('Firestore update failed (non-fatal): $firestoreError');
          // We continue to HomePage even if Firestore sync fails
        }
      }
      
      if (mounted) {
        debugPrint('Navigating to HomePage...');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
          (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth Error: ${e.code} - ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'An error occurred')),
        );
      }
    } catch (e) {
      debugPrint('Unexpected Login Error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
              fontFamily: 'serif', fontSize: 18, fontWeight: FontWeight.bold),
        ),
        TextField(
          controller: controller,
          obscureText: isPassword,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            suffixIcon: isPassword
                ? const Icon(Icons.visibility_off_outlined, color: Colors.black)
                : null,
            suffixIconConstraints:
                const BoxConstraints(minWidth: 40, minHeight: 24),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSocialBtn({
    required String text,
    required Color bgColor,
    required Widget iconWidget,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: bgColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 0,
          ),
          onPressed: () {},
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                padding: const EdgeInsets.all(4),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Center(child: iconWidget),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                text,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  fontFamily: 'serif',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status bar
              Padding(
                padding: const EdgeInsets.only(bottom: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '9:41',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.signal_cellular_4_bar, size: 18, color: Colors.black),
                        SizedBox(width: 6),
                        Icon(Icons.wifi, size: 18, color: Colors.black),
                        SizedBox(width: 6),
                        Icon(Icons.battery_full, size: 18, color: Colors.black),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Header
              Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Color(0xFFD67B48),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.black, size: 20),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.flare,
                          color: Color(0xFFD67B48), size: 40),
                      const Text(
                        'IdeateStore',
                        style: TextStyle(
                          color: Color(0xFFD67B48),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'sans-serif',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
              // Welcome Text
              const Text(
                'Welcome!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please login or sign up to continue\nexploring the app',
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'serif',
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 40),
              
              // Input Fields
              _buildTextField('Email', _emailController),
              _buildTextField('Password', _passwordController, isPassword: true),
              const SizedBox(height: 8),
              
              // Login Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD67B48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _isLoading ? null : _login,
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text(
                        'Login',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'serif',
                        ),
                      ),
                ),
              ),
              
              // Divider OR
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Center(
                  child: Text('or',
                      style: TextStyle(
                          fontFamily: 'serif',
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                ),
              ),
              
              // Social Buttons
              _buildSocialBtn(
                text: 'Continue with Facebook',
                bgColor: const Color(0xFF465EA9), // Indigo
                iconWidget:
                    const Icon(Icons.facebook, color: Colors.black, size: 20),
              ),
              _buildSocialBtn(
                text: 'Continue with Google', // Addressed typo from image mock
                bgColor: const Color(0xFFE0E0E0),
                iconWidget: const Text(
                  'G',
                  style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 18),
                ),
              ),
              _buildSocialBtn(
                text: 'Continue with Apple',
                bgColor: const Color(0xFFE0E0E0),
                iconWidget:
                    const Icon(Icons.apple, color: Colors.black, size: 20),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

