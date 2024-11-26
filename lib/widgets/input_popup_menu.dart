import '../app_export.dart';

class InputDropdownList extends StatelessWidget {
  const InputDropdownList(
      {Key? key,
       this.labelText,
         this.valueText,
         this.valueStyle,
          this.items,
         required this.onPressed,
         this.selectedValue})
      : super(key: key);

  final String? labelText;
  final String? valueText;
  final TextStyle? valueStyle;
  final List<String>? items;
  final Function() onPressed;
  final ValueChanged<String>? selectedValue;

  _popupMenuItems() {
    var popupMenuItemList = <PopupMenuItem<String>>[];
    for (var itemValue in items!) {
      popupMenuItemList.add(
          PopupMenuItem<String>(value: itemValue, child: Text(itemValue)));
    }
    return popupMenuItemList;
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      padding: EdgeInsets.zero,
      onSelected: (value) {
        selectedValue!(value);
      },
      itemBuilder: (BuildContext context) => _popupMenuItems(),
      child: InkWell(
        child: InputDecorator(
          decoration: InputDecoration.collapsed(
            border: InputBorder.none,
            hintText: labelText,
          ),
          baseStyle: valueStyle,
          child: Row(
            children: [
              Text(valueText!, style: valueStyle),
              Icon(Icons.arrow_drop_down,
                  color: Theme.of(context).brightness == Brightness.light
                      ? Colors.white
                      : Colors.white70),
            ],
          ),
        ),
      ),
    );
  }
}