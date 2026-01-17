import 'package:flutter/material.dart';

import '../../../core/constants/image_constant.dart';
import '../../../api_service/api_controller.dart';

class AboutUsScreen extends StatefulWidget {
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  State<AboutUsScreen> createState() => _AboutUsScreenState();
}

class _AboutUsScreenState extends State<AboutUsScreen> {
  final ApiController _apiController = ApiController();
  late Future<String> _aboutUsFuture;

  @override
  void initState() {
    super.initState();
    _aboutUsFuture = _apiController.fetchAboutUs();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      // Using a custom transparent app bar to blend with the header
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
          'About Us',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<String>(
                    future: _aboutUsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      } else if (snapshot.hasError) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Failed to load About Us',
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
                                    _aboutUsFuture = _apiController.fetchAboutUs();
                                  });
                                },
                                child: const Text('Retry'),
                              ),
                            ),
                          ],
                        );
                      } else {
                        final desc = (snapshot.data ?? '').replaceAll("\r\n", "\n");
                        return Text(
                          desc,
                          style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.6),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 32),

                  const Text(
                    'Key Features',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildFeatureGrid(),

                  const SizedBox(height: 32),
                  const Text(
                    'Get in Touch',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildContactCard(),

                  const SizedBox(height: 40),
                  const Center(
                    child: Text(
                      'Version 1.0.0',
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFE3F2FD),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                )
              ],
            ),
            child: Image.asset(
              ImageConstant.imgLogo,
              width: 60,
              height: 60,
              fit: BoxFit.contain,
            ),

          ),
          const SizedBox(height: 16),
          const Text(
            'TalkUp',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 1),
          ),
          const Text(
            'Connect. Communicate. Translate.',
            style: TextStyle(fontSize: 14, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 2.5,
      children: [
        _buildFeatureItem(Icons.mic_none_rounded, 'Voice'),
        _buildFeatureItem(Icons.translate_rounded, 'Text'),
        _buildFeatureItem(Icons.history_rounded, 'History'),
        _buildFeatureItem(Icons.security_rounded, 'Secure'),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String label) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Colors.blue, Color(0xFF1976D2)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _contactRow(Icons.email_outlined, 'support@talkup.com'),
          const Divider(color: Colors.white24, height: 30),
          _contactRow(Icons.phone_android_outlined, '+1 (555) 123-4567'),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(width: 15),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}