import 'package:flutter/material.dart';
import '../../../api_service/api_controller.dart';
import 'package:intl/intl.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  const TermsAndConditionsScreen({Key? key}) : super(key: key);

  @override
  State<TermsAndConditionsScreen> createState() => _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  final ApiController _apiController = ApiController();
  late Future<Map<String, String>> _termsFuture;

  @override
  void initState() {
    super.initState();
    _termsFuture = _apiController.fetchTermsAndConditions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<Map<String, String>>(
        future: _termsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusHeader(null),
                  const SizedBox(height: 24),
                  Text(
                    'Failed to load Terms & Conditions',
                    style: TextStyle(fontSize: 15, color: Colors.red.shade400),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 36,
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _termsFuture = _apiController.fetchTermsAndConditions();
                        });
                      },
                      child: const Text('Retry'),
                    ),
                  ),
                ],
              ),
            );
          }

          final content = (snapshot.data?['content'] ?? '').replaceAll("\r\n", "\n");
          final updatedAt = snapshot.data?['updated_at'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusHeader(updatedAt),
                const SizedBox(height: 24),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 20),
                _buildContactInfo(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusHeader(String? updatedAt) {
    final String formatted = _formatDate(updatedAt);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.blue, size: 20),
          const SizedBox(width: 12),
          Text(
            'Last updated: ' + formatted,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.blue,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? updatedAt) {
    if (updatedAt == null || updatedAt.isEmpty) return 'N/A';
    try {
      final tryParsed = DateTime.tryParse(updatedAt);
      if (tryParsed != null) {
        return DateFormat('MMM d, yyyy').format(tryParsed.toLocal());
      }
      final parsed = DateFormat('yyyy-MM-dd HH:mm:ss').parse(updatedAt, true).toLocal();
      return DateFormat('MMM d, yyyy').format(parsed);
    } catch (_) {
      return updatedAt;
    }
  }

  Widget _buildContactInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: const [
          Text(
            'Questions?',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Reach out to us at support@talkup.com',
            style: TextStyle(color: Colors.blue),
          ),
        ],
      ),
    );
  }
}