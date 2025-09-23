import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';
import '../controller/acadamy_controller.dart';
import 'language_dropdown_widget.dart';

class AcademyScreen extends GetView<AcademyController> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: whiteColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Column(
          children: [
            Text("Academy", style: TextStyle(fontSize: 28, color: Colors.grey[700], fontWeight: FontWeight.bold)),
          ],
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
                child: Text(
                  "Learn languages",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
                )),
            const SizedBox(height: 100),
            LanguageDropdown(
              label: "Select your language",
              valueRx: controller.baseLanguage,
              items: controller.languages,
            ),
            const SizedBox(height: 32),
            LanguageDropdown(
              label: "Select language to learn",
              valueRx: controller.learnLanguage,
              items: controller.languages,
            ),
            const SizedBox(height: 50),
            Center(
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
                  Get.toNamed(AppRoutes.academySelection);
                },
                child: const Text(
                  "Submit",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
