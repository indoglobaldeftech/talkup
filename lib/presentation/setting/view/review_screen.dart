import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../../app_export.dart';
import '../../../core/constants/image_constant.dart';
import '../../../widgets/custom_image_view.dart';
import '../controllers/voice_setting_controller.dart';

class FeedbackScreen extends GetWidget<VoiceSettingController> {
  final int _rating = 3;
  final TextEditingController _controller = TextEditingController();
  final int _maxLength = 300;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
            onPressed: () {
               Get.back();
            }, // implement your drawer logic
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          toolbarHeight: 80,
          centerTitle: true,
          title: Column(
            children: [ // replace with your logo asset
              Text(
                "Feedback",
                style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
            ],
          )
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Rate us",
                style: TextStyle(fontSize: 26, color: Colors.grey[700]),
              ),
              Row(
                children: List.generate(
                  5, (index) =>
                      IconButton(
                        icon: Icon(
                          Icons.star,
                          color: index < _rating ? Colors.yellow : Colors
                              .grey[300],
                          size: 40,
                        ),
                        onPressed: () {
                          /*setState(() {
                            _rating = index + 1;
                          });*/
                        },
                      ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                "Feedback",
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
              ),
              const SizedBox(height: 6),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  color: Colors.grey[100],
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 6,
                  maxLength: _maxLength,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(16),
                    counterText: '',
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    "${_controller.text.length}/${_maxLength}",
                    style: const TextStyle(color: Colors.grey, fontSize: 17),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 53),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {
                      // Handle submit logic here
                    },
                    child: const Text(
                      "Submit Feedback",
                      style: TextStyle(fontSize: 18, color: Colors.white),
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

