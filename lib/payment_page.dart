import 'package:flutter/material.dart';
import 'complete_page.dart';
import 'card_payment_page.dart';
import 'instalment_page.dart';
import 'widgets/custom_widgets.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = '';

  Widget _buildPaymentCard(String title, List<String> trailingImagePaths) {
    bool isSelected = selectedMethod == title;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD67B48).withOpacity(0.2) : const Color(0xFFE0E0E0),
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: const Color(0xFFD67B48), width: 2) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            for (var path in trailingImagePaths)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Image.asset(path, height: 28),
              ),
            const SizedBox(width: 8),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? const Color(0xFFD67B48) : Colors.black,
            ),
          ],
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
                        decoration: const BoxDecoration(
                          color: Color(0xFFD67B48),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            const Text('Select Payment Method', style: TextStyle(fontFamily: 'serif', fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            
            // List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildPaymentCard('Credit/Debit Card', [
                    'assets/images/payment/download_1.png',
                    'assets/images/payment/download_2.png',
                    'assets/images/payment/download_3.png',
                  ]),
                  _buildPaymentCard('Cash on Delivery', [
                    'assets/images/payment/download_4.png',
                  ]),
                  _buildPaymentCard('Instalment', [
                    'assets/images/payment/download_5.png',
                  ]),
                ],
              ),
            ),
            
            // Bottom Summary Panel
            Container(
              color: const Color(0xFFE0E0E0),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSummaryRow('Sub Total', '\$210.00'),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Discount', '\$40.00'),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Total Amount', '\$89.00'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: selectedMethod.isEmpty 
                        ? null 
                        : () {
                            if (selectedMethod == 'Credit/Debit Card') {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const CardPaymentPage()));
                            } else if (selectedMethod == 'Instalment') {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const InstalmentPage()));
                            } else {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const CompletePage()));
                            }
                          },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD67B48),
                        disabledBackgroundColor: Colors.grey.shade400,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Pay Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 22)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 16)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'serif', fontSize: 16)),
      ],
    );
  }
}
