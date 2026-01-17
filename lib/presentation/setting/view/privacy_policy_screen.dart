import 'package:flutter/material.dart';
import 'package:talkup/api_service/api_controller.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({Key? key}) : super(key: key);

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  late Future<Map<String, String>> _future;

  @override
  void initState() {
    super.initState();
    debugPrint('PrivacyPolicyScreen: initiating privacy policy fetch');
    _future = ApiController()
        .fetchPrivacyPolicy()
        .then((value) {
          debugPrint(
              'PrivacyPolicyScreen: fetch success. updated_at=' + (value['updated_at'] ?? '') + ', content_len=' + ((value['content'] ?? '').length).toString());
          return value;
        })
        .catchError((e) {
          debugPrint('PrivacyPolicyScreen: fetch error: ' + e.toString());
          throw e;
        });
  }

  String _normalize(String s) {
    return s.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Ensure the background color matches your gradient start for a seamless look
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
          'Privacy Policy',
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
        child: SafeArea( // Prevents content from hitting the bottom/sides awkwardly
          child: FutureBuilder<Map<String, String>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading privacy policy...', style: TextStyle(color: Colors.black54)),
                    ],
                  ),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: Colors.redAccent, size: 36),
                        const SizedBox(height: 12),
                        const Text('Failed to load Privacy Policy', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(snapshot.error.toString(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              debugPrint('PrivacyPolicyScreen: retrying fetch');
                              _future = ApiController().fetchPrivacyPolicy();
                            });
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final data = snapshot.data ?? {'content': '', 'updated_at': ''};
              final content = _normalize(data['content'] ?? '');
              final updatedAt = data['updated_at'] ?? '';

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (updatedAt.isNotEmpty)
                      Text(
                        'Last updated: ' + updatedAt,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black45,
                        ),
                      ),
                    const SizedBox(height: 32),
                    Text(
                      content,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // Helper method to keep code clean and consistent
  Widget _buildSection(String title, String content, {bool isList = false, List<String>? bulletPoints}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          content,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.black87, // Better readability than grey
            height: 1.6,
          ),
        ),
        if (isList && bulletPoints != null) ...[
          const SizedBox(height: 8),
          ...bulletPoints.map((point) => Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                Expanded(child: Text(point, style: const TextStyle(fontSize: 14, height: 1.4))),
              ],
            ),
          )),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}