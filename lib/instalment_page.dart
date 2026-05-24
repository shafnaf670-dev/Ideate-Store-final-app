import 'package:flutter/material.dart';
import 'complete_page.dart';
import 'widgets/custom_widgets.dart';

class InstalmentPage extends StatelessWidget {
  const InstalmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusBarMockup(),
              const SizedBox(height: 10),
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(color: Color(0xFFD67B48), shape: BoxShape.circle),
                      child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
                    ),
                  ),
                  const SizedBox(width: 20),
                  const Text('Instalment Plan', style: TextStyle(fontFamily: 'serif', fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 40),
              Center(child: Image.asset('assets/images/payment/download_5.png', height: 120)),
              const SizedBox(height: 40),
              const Text('Select Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              _buildPlanOption('3 Months', '0% Interest', '\$30.00 / month'),
              _buildPlanOption('6 Months', '5% Interest', '\$16.50 / month'),
              _buildPlanOption('12 Months', '10% Interest', '\$9.20 / month'),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const CompletePage()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD67B48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text('Subscribe Plan', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanOption(String duration, String interest, String price) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(duration, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text(interest, style: const TextStyle(color: Colors.grey)),
            ],
          ),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFFD67B48))),
        ],
      ),
    );
  }
}
