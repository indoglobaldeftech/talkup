import 'package:talkup/app_export.dart';
import '../controllers/drawer_controller.dart';

class CustomDrawer extends GetWidget<DrawerCustomController> {
  const CustomDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          _buildUserProfileHeader(),
          Expanded(
            child: _buildMenuItems(),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildUserProfileHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            grayLightColor,
            grayLightColor,
            grayLightColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 10,right: 10,top: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Single Obx for entire user profile section
              Obx(() => Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 37,
                          backgroundImage:
                              controller.userImage.value.isNotEmpty ? NetworkImage(controller.userImage.value) : null,
                          backgroundColor: Colors.white,
                          child: controller.userImage.value.isEmpty
                              ? Icon(Icons.person, size: 40, color: Colors.grey[600])
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.userName.value,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              controller.userMobile.value,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    // Single Obx wrapping the entire list
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: controller.menuItems.length,
      itemBuilder: (context, index) {
        final item = controller.menuItems[index];
        final isSelected = controller.selectedIndex.value == index;
        return GestureDetector(
          onTap: () => controller.selectMenuItem(index),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12,vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  item['icon'],
                  color: isSelected ? blackColor : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 8,),
                Text(
                  item['title'],
                  style: TextStyle(
                    color: isSelected ? blackColor : Colors.grey[800],
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                )
              ],
            ),
            /*child:  ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
              ),
              leading: Icon(
                item['icon'],
                color: isSelected ? Colors.white : Colors.grey[600],
                size: 24,
              ),
              title: Text(
                item['title'],
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[800],
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              selected: isSelected,
              selectedTileColor: const Color(0xff2c2e56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              onTap: () => controller.selectMenuItem(index),
            ),*/
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    // No Obx needed here - static content
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'TalkUp $appVersionName',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
