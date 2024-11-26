import 'package:flutter_svg/svg.dart';

import '../app_export.dart';

class CustomCard extends StatelessWidget {
  final String icon;
  final String text;
  const CustomCard({super.key, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) {
    return Card(
      surfaceTintColor: whiteColor,
      color: whiteColor,
      child: Container(
        width: 150.h,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.0)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 35.0,
              height: 35.0,
              child: SvgPicture.asset(
                icon,
              ),
            ),
            const SizedBox(height: 4.0),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
