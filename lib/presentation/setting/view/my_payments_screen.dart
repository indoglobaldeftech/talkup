import 'package:flutter/material.dart';
import 'package:talkup/widgets/custom_app_bar.dart';

class MyPaymentsScreen extends StatelessWidget {
  const MyPaymentsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ensure content starts below the AppBar to fix the overlap seen in your screenshot
      extendBodyBehindAppBar: false,
      backgroundColor: const Color(0xFFf5f7fa),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFE3F2FD), // Your desired color

        // --- ADD THESE TWO LINES ---
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        // ---------------------------
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
            'My Payments',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFf5f7fa), Colors.white],
          ),
        ),
        child: Column(
          children: [
            // Summary Cards - Fixed Overflow by using Flexible
            Container(
              margin: const EdgeInsets.all(20.0),
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Total Spent Card
                  Expanded(
                    child: _buildSummaryCard(
                      'Total Spent',
                      '₹10,499', // Converted to Rupee
                      Icons.account_balance_wallet_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // This Month Card
                  Expanded(
                    child: _buildSummaryCard(
                      'This Month',
                      '₹2,099', // Converted to Rupee
                      Icons.insights_rounded,
                    ),
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Payment History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),

            Expanded(
              child: _buildPaymentHistory(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD), // Light blue shade
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 4),
          FittedBox( // Ensures text scales down instead of overflowing
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentHistory() {
    final List<Map<String, dynamic>> payments = [
      {
        'date': 'Dec 25, 2025',
        'amount': '₹2,099',
        'method': 'Visa •••• 1234',
        'status': 'Completed',
        'type': 'Monthly Plan',
      },
      {
        'date': 'Nov 20, 2025',
        'amount': '₹1,599',
        'method': 'UPI / GPay',
        'status': 'Completed',
        'type': 'Add-on Pack',
      },
      {
        'date': 'Oct 15, 2025',
        'amount': '₹4,199',
        'method': 'Visa •••• 1234',
        'status': 'Completed',
        'type': 'Premium Plan',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          decoration: BoxDecoration(
              color: Colors.white, // Setting card color to White
              borderRadius: BorderRadius.circular(12.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16.0),
            leading: CircleAvatar(
              backgroundColor: Colors.green.withOpacity(0.1),
              child: const Icon(Icons.payment, color: Colors.green, size: 20),
            ),
            title: Text(
              payment['type'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${payment['date']}\n${payment['method']}"),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  payment['amount'],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Completed',
                    style: TextStyle(fontSize: 10, color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}