import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talkup/core/utils/pref_utils.dart';
import '../../../api_service/api_controller.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/services.dart';

// Assuming you have this widget, otherwise use AppBar
// import 'package:talkup/widgets/custom_app_bar.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({Key? key}) : super(key: key);

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  int _selectedRating = 4; // Default rating
  final TextEditingController _feedbackController = TextEditingController();
  final ApiController _apiController = ApiController();

  // Color Palette derived from the image
  final Color _primaryBlue = const Color(0xFF0058C9);
  final Color _lightBlueBg = const Color(0xFFEFF3FA);
  final Color _borderColor = const Color(0xFFE0E0E0);
  final Color _textColor = const Color(0xFF1A1A1A);

  void showThankYouDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 120,
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 600),
                    builder: (context, t, child) {
                      final double o = t.clamp(0.0, 1.0).toDouble();
                      final double s = 0.85 + 0.15 * Curves.easeOutBack.transform(t);
                      return Opacity(
                        opacity: o,
                        child: Transform.scale(
                          scale: s,
                          child: Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: _lightBlueBg,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _primaryBlue.withOpacity(0.08),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              size: 56,
                              color: _primaryBlue,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Thank you for your feedback',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _textColor),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.only(bottom: 12, right: 12),
          actions: [
            SizedBox(
              height: 40,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(dialogCtx).pop();
                  Future.microtask(() {
                    Navigator.of(ctx).pop();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Feedback',
          style: TextStyle(
            color: _textColor,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Rating Section (The Light Blue Container)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                decoration: BoxDecoration(
                  color: _lightBlueBg,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  children: [
                    Text(
                      'Rate your experience',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                        color: _textColor,
                      ),
                    ),
                    const SizedBox(height: 16.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedRating = index + 1;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: Icon(
                              index < _selectedRating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: _primaryBlue,
                              size: 42.0,
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20.0),

              // 2. Feedback Input Field
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: _borderColor),
                ),
                child: TextField(
                  controller: _feedbackController,
                  maxLines: 5,
                  style: TextStyle(color: _textColor),
                  decoration: const InputDecoration(
                    hintText: 'Tell us more (optional)',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16.0),
                  ),
                ),
              ),

              const SizedBox(height: 24.0),

              // 3. Submit Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      final prefs = await SharedPreferences.getInstance();
                      int? userId = prefs.getInt('user_id');

                      if (userId == null || userId == 0) {
                        // Fallback: try secure storage via PrefUtils
                        final securePrefs = PrefUtils();
                        final userIdStr = await securePrefs.getString('user_id');
                        if (userIdStr != null && userIdStr.isNotEmpty) {
                          final parsed = int.tryParse(userIdStr);
                          if (parsed != null && parsed > 0) {
                            userId = parsed;
                            // Cache to SharedPreferences for consistency
                            await prefs.setInt('user_id', parsed);
                          }
                        }
                      }

                      if (userId == null || userId == 0) {
                        print("ERROR: No user_id found in SharedPreferences");
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Unable to submit feedback: user not found')),
                        );
                        return;
                      }

                      final review = _feedbackController.text.trim();

                      print("REQUEST PAYLOAD: {'user_id': $userId, 'rating': $_selectedRating, 'review': '$review'}");
                      final response = await _apiController.submitRating(
                        userId: userId,
                        rating: _selectedRating,
                        review: review,
                      );
                      print("RESPONSE: Submit rating API raw response: $response");

                      showThankYouDialog(context);
                    } catch (e) {
                      print("ERROR: Failed to submit rating: $e");
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Failed to submit feedback. Please try again.')),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  child: const Text(
                    'Submit Feedback',
                    style: TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}