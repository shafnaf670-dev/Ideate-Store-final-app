import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payment_page.dart';
import 'widgets/custom_widgets.dart';

class DeliveryDetailsPage extends StatefulWidget {
  const DeliveryDetailsPage({super.key});

  @override
  State<DeliveryDetailsPage> createState() => _DeliveryDetailsPageState();
}

class _DeliveryDetailsPageState extends State<DeliveryDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _postalCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _isSaving = false;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadExistingDetails();
  }

  /// Pre-fill form if user already has delivery details saved
  Future<void> _loadExistingDetails() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final delivery = data['deliveryDetails'] as Map<String, dynamic>?;
      if (delivery != null) {
        _nameCtrl.text = delivery['name'] ?? '';
        _phoneCtrl.text = delivery['phone'] ?? '';
        _addressCtrl.text = delivery['address'] ?? '';
        _cityCtrl.text = delivery['city'] ?? '';
        _postalCtrl.text = delivery['postalCode'] ?? '';
        _noteCtrl.text = delivery['note'] ?? '';
      } else {
        // Fall back to username as default name
        _nameCtrl.text = data['username'] ?? '';
      }
    }

    if (mounted) setState(() => _loaded = true);
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'deliveryDetails': {
        'name': _nameCtrl.text.trim(),
        'phone': _phoneCtrl.text.trim(),
        'address': _addressCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'postalCode': _postalCtrl.text.trim(),
        'note': _noteCtrl.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }
    });

    setState(() => _isSaving = false);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PaymentPage()),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _postalCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : Colors.black;
    final Color fieldFill = isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF5F5F5);
    final Color borderColor = isDark ? Colors.white24 : Colors.black12;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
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
                        child: Icon(Icons.arrow_back_ios_new, color: textColor, size: 20),
                      ),
                    ),
                  ),
                  Text(
                    'Delivery Details',
                    style: TextStyle(fontFamily: 'serif', fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
                  ),
                ],
              ),
            ),

            // Form body
            Expanded(
              child: !_loaded
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFD67B48)))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Illustration / info banner
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFFD67B48), Color(0xFFB85C30)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.local_shipping_outlined, color: Colors.white, size: 40),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text(
                                          'Where should we deliver?',
                                          style: TextStyle(color: Colors.white, fontFamily: 'serif', fontSize: 16, fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          'Fill in your details so we can get your order to you safely.',
                                          style: TextStyle(color: Colors.white70, fontFamily: 'serif', fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 28),

                            _sectionLabel('Personal Info', textColor),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _nameCtrl,
                              label: 'Full Name',
                              hint: 'e.g. John Doe',
                              icon: Icons.person_outline,
                              fill: fieldFill,
                              border: borderColor,
                              textColor: textColor,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                            ),
                            const SizedBox(height: 16),
                            _buildField(
                              controller: _phoneCtrl,
                              label: 'Contact Number',
                              hint: 'e.g. 0771234567',
                              icon: Icons.phone_outlined,
                              fill: fieldFill,
                              border: borderColor,
                              textColor: textColor,
                              keyboardType: TextInputType.phone,
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return 'Phone number is required';
                                if (v.trim().length < 9) return 'Enter a valid phone number';
                                return null;
                              },
                            ),

                            const SizedBox(height: 28),
                            _sectionLabel('Delivery Address', textColor),
                            const SizedBox(height: 12),
                            _buildField(
                              controller: _addressCtrl,
                              label: 'Street Address',
                              hint: 'e.g. 34/C, Main Street',
                              icon: Icons.home_outlined,
                              fill: fieldFill,
                              border: borderColor,
                              textColor: textColor,
                              validator: (v) => v == null || v.trim().isEmpty ? 'Address is required' : null,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: _buildField(
                                    controller: _cityCtrl,
                                    label: 'City',
                                    hint: 'e.g. Kandy',
                                    icon: Icons.location_city_outlined,
                                    fill: fieldFill,
                                    border: borderColor,
                                    textColor: textColor,
                                    validator: (v) => v == null || v.trim().isEmpty ? 'City required' : null,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _buildField(
                                    controller: _postalCtrl,
                                    label: 'Postal Code',
                                    hint: 'e.g. 20000',
                                    icon: Icons.markunread_mailbox_outlined,
                                    fill: fieldFill,
                                    border: borderColor,
                                    textColor: textColor,
                                    keyboardType: TextInputType.number,
                                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 28),
                            _sectionLabel('Additional Notes (Optional)', textColor),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _noteCtrl,
                              maxLines: 3,
                              style: TextStyle(fontFamily: 'serif', color: textColor),
                              decoration: InputDecoration(
                                hintText: 'e.g. Leave at the gate, ring the bell...',
                                hintStyle: TextStyle(fontFamily: 'serif', color: isDark ? Colors.white38 : Colors.black38),
                                prefixIcon: Icon(Icons.notes_outlined, color: const Color(0xFFD67B48)),
                                filled: true,
                                fillColor: fieldFill,
                                contentPadding: const EdgeInsets.all(16),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(color: borderColor),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFD67B48), width: 1.5),
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // Save & Continue button
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _isSaving ? null : _saveAndContinue,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD67B48),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  elevation: 4,
                                ),
                                child: _isSaving
                                    ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: const [
                                          Text(
                                            'Save & Continue to Payment',
                                            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 18),
                                          ),
                                          SizedBox(width: 10),
                                          Icon(Icons.arrow_forward, color: Colors.black),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(),
    );
  }

  Widget _sectionLabel(String label, Color textColor) {
    return Row(
      children: [
        Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFFD67B48), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(fontFamily: 'serif', fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color fill,
    required Color border,
    required Color textColor,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontFamily: 'serif', color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontFamily: 'serif', color: const Color(0xFFD67B48)),
        hintText: hint,
        hintStyle: TextStyle(fontFamily: 'serif', color: isDark ? Colors.white38 : Colors.black38),
        prefixIcon: Icon(icon, color: const Color(0xFFD67B48)),
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFD67B48), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}
