import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LanguageDropdown extends StatelessWidget {
  final String label;
  final RxString valueRx;
  final List<String> items;

  const LanguageDropdown({super.key, 
    required this.label,
    required this.valueRx,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 16, color: Colors.grey[600], fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blueGrey.shade300, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Obx(() => DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: valueRx.value,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, size: 36, color: Colors.black),
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              items: items.map((lang) {
                return DropdownMenuItem(value: lang, child: Text(lang));
              }).toList(),
              onChanged: (val) => valueRx.value = val!,
            ),
          )),
        ),
      ],
    );
  }
}
