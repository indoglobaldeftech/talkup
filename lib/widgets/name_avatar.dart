import '../app_export.dart';

class InitialsAvatar extends StatelessWidget {
  final String name;
  const InitialsAvatar({super.key, required this.name});
  String _getInitials(String name) {
    List<String> nameParts = name.split(' ');
    String initials = '';
    if (nameParts.length > 1) {
      initials = nameParts[0][0];
    } else if (nameParts.length == 1) {
      initials = nameParts[0][0];
    }
    return initials.toUpperCase();
  }
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 45, // Adjust the size as needed
      height: 45,
      margin: const EdgeInsets.only(right: 10),// Adjust the size as needed
      decoration: BoxDecoration(
        color: offerBigColor, // Background color of the CircleAvatar
        shape: BoxShape.circle,
        border: Border.all(
          color: secondaryColor, // Border color
          width: 1, // Border width
        ),
      ),
      child: CircleAvatar(
        backgroundColor:offerBigColor, // Ensure the background color matches the container
        child: Text(
          _getInitials(name),
          style: const TextStyle(
            color: blackColor,
            fontSize: 24, // Adjust font size as needed
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }
}