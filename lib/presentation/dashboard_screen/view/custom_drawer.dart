import 'package:talkup/app_export.dart';
import '../../../widgets/custom_image_view.dart';
import '../controllers/drawer_controller.dart';

class CustomDrawer extends GetWidget<DrawerCustomController> {
  const CustomDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          _buildUserProfileHeader(),
          const SizedBox(height: 20,),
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
            grayLightExtraColor,
            grayLightExtraColor,
            grayLightExtraColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Container(
        width: double.maxFinite,
        padding: const EdgeInsets.only(left: 10, right: 10, top: 40, bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomImageView(
              width: 100,
              imagePath: ImageConstant.imgLogo,
            ),
            const Row(
              children: [
                Text(
                  "V1.0 - BETA",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            )
            // Single Obx for entire user profile section
           /* Obx(() => Row(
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
                )),*/
          ],
        ),
      ),
    );
  }

  /*Widget _buildMenuItems() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: controller.menuItems.length,
      itemBuilder: (context, index) {
        final item = controller.menuItems[index];
        final isSelected = controller.selectedIndex.value == index;
        return GestureDetector(
          onTap: () {
            if (index != 9) {
              controller.selectMenuItem(index);
            } else {
              Get.back();
              showLogout();
            }
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: EdgeInsets.only(
              bottom: (index == 3 || index == 6 || index == 9) ? 40 : 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(
                  item['icon'],
                  color: isSelected ? blackColor : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(
                  width: 8,
                ),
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
          ),
        );
      },
    );
  }*/


  Widget _buildMenuItems() {
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: controller.menuItems.length,
      itemBuilder: (context, index) {
        final item = controller.menuItems[index];
        final isSelected = controller.selectedIndex.value == index;
        double bottomPadding = 8;
        if (index == 2 || index == 6) {
          bottomPadding = 40;
        }

        return GestureDetector(
          onTap: () {
            if (index != 10){
              if(index == 2){
                Get.toNamed(AppRoutes.academyScreen);
                return;
              }
              controller.selectMenuItem(index);
            } else {
              Get.back();
              showLogout();
            }
          },
          
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: EdgeInsets.only(bottom: bottomPadding),
            child: Row(
              children: [
                // Add vertical divider above Feedback (index 3)
                if(index == 3)
                  const Padding(
                    padding: EdgeInsets.only(right: 8.0),
                    child: SizedBox(
                      width: 1,
                      height: 20,
                      child: ColoredBox(color: Colors.grey),
                    ),
                  ),

                Icon(
                  item['icon'],
                  color: isSelected ? blackColor : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  item['title'],
                  style: TextStyle(
                    color: isSelected ? blackColor : Colors.grey[800],
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }


  // Widget _buildMenuItems() {
  //   return ListView.builder(
  //     padding: EdgeInsets.zero,
  //     itemCount: controller.menuItems.length,
  //     itemBuilder: (context, index) {
  //       final item = controller.menuItems[index];
  //       final isSelected = controller.selectedIndex.value == index;
  //       // Determine extra bottom padding to create grouping space
  //       double bottomPadding = 8;
  //       if (index == 2 || index == 6) {
  //         // After 3rd and 7th item, add extra bottom padding (group separation)
  //         bottomPadding = 40;
  //       }
  //       return GestureDetector(
  //         onTap: () {
  //           if (index != 10){
  //             if(index == 2){
  //               Get.toNamed(AppRoutes.academyScreen);
  //               return;
  //             }
  //             controller.selectMenuItem(index);
  //           } else {
  //             Get.back();
  //             showLogout();
  //           }
  //         },
  //         child: Container(
  //           margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  //           padding: EdgeInsets.only(bottom: bottomPadding),
  //           child: Row(
  //             mainAxisAlignment: MainAxisAlignment.start,
  //             children: [
  //               Icon(
  //                 item['icon'],
  //                 color: isSelected ? blackColor : Colors.grey[600],
  //                 size: 20,
  //               ),
  //               const SizedBox(width: 8),
  //               Text(
  //                 item['title'],
  //                 style: TextStyle(
  //                   color: isSelected ? blackColor : Colors.grey[800],
  //                   fontSize: 15,
  //                   fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  static void showLogout() {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back(); // Close dialog
              _performLogout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
  /// Logout action
  static void _performLogout() {
    // Add your logout logic here
    Get.offAllNamed(AppRoutes.loginScreen);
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
