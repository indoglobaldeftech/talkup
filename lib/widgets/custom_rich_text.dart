import '../app_export.dart';

class CustomRichText extends StatelessWidget {
  final String firstText;
  final String secondText;
  final TextStyle firstTextStyle;
  final TextStyle secondTextStyle;
  final VoidCallback? onTap;

  const CustomRichText({
    super.key,
    required this.firstText,
    required this.secondText,
    this.firstTextStyle = const TextStyle(color: Colors.black),
    this.secondTextStyle =
        const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RichText(
        text: TextSpan(
          text: firstText,
          style: firstTextStyle,
          children: <TextSpan>[
            TextSpan(
              text: " $secondText",
              style: secondTextStyle,
            ),
          ],
        ),
      ),
    );
  }
}
