import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:talkup/app_export.dart';
import '../controller/acadamy_controller.dart';
class AcademySectionScreen extends GetView<AcademyController> {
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
        padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            Obx(() => Text(
              "Learn ${controller.learnLanguage.value}",
              style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w400),
            )),
            const SizedBox(height: 30),
            ...controller.sections.map((section) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 10.0),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                  ),
                  onPressed: () {
                    // Handle navigation by section here
                  },
                  child: Text(
                    section,
                    style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
