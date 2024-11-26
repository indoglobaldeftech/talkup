import 'dart:async';
import 'package:lottie/lottie.dart';
import '../app_export.dart';
import '../core/utils/text_style.dart';
import 'custom_button.dart';

showLoader(context) {
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (context) {
      return   const WillPopScope(
        onWillPop: _onWillPop,
        child: SizedBox(
          height: 50,
          width: 50,
          child: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
            ),
          ),
        ),
      );
    },
  );
}
Future<bool> _onWillPop() async {
  return false;
}
Widget progressWithNameDialog (context , {name}){
  return SizedBox(
    height: MediaQuery.of(context).size.height,
    width: MediaQuery.of(context).size.width,
    child: Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
                color: primaryColor
            ),
          ),
          const SizedBox(width: 10,),
          Text("${name ?? "Loading......"}",style: CustomTextStyle().normalText,)
        ],
      ),
    ),
  );
}


Future<void> logoutDialog(context)  {
  return showDialog(
    context: context,
    builder: (context) =>  AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            "assets/images/logo_white.png",
            width: 50,
            color: primaryColor,
          ),
          const SizedBox(height: 10),
          Text('Are you sure ?', style: CustomTextStyle().normalText),
          const SizedBox(height: 5),
          Text('you want to Logout',
              style:CustomTextStyle().normalText),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop(false);
                },
                child: const RoundedButtonButton(
                  color: whiteColor,
                  height: 35,
                  width: 110,
                  txt: "Cancel",
                  textColor: primaryColor,
                  borderColor: primaryColor,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: const RoundedButtonButton(
                  color: primaryColor,
                  height: 35,
                  width: 110,
                  txt: "Continue",
                  textColor: whiteColor,
                  borderColor: primaryColor,
                ),
              ),
            ],
          )
        ],
      ),
    ),
  );
}
Future<void> customDialog(context,title,subTitle,isHeaderImage,{dialogType,image,buttonCancelColor,buttonOkColor,cancelString,okString})  {
  return showDialog(
    context: context,
    builder: (context) =>  AlertDialog(
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20)
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          isHeaderImage == true ?
          Image.asset(
            "$image",
            width: 50,
            color: primaryColor,
          ):Container(),
          const SizedBox(height: 10),
          Text('$title', style: CustomTextStyle().normalText),
          const SizedBox(height: 5),
          Text('$subTitle',
              style: CustomTextStyle().normalText),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pop(false);
                },
                child: RoundedButtonButton(
                  color: whiteColor,
                  height: 35,
                  width: 110,
                  txt: "${cancelString ?? "Cancel"}",
                  textColor: buttonCancelColor ?? primaryColor,
                  borderColor: buttonCancelColor ?? primaryColor,
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: RoundedButtonButton(
                  color:buttonOkColor ?? primaryColor,
                  height: 35,
                  width: 110,
                  txt: "${okString ?? "Ok"}",
                  textColor: whiteColor,
                  borderColor: buttonOkColor ?? primaryColor,
                ),
              ),
            ],
          )
        ],
      ),
    ),
  );
}
Future<void> internetConnectionDialog(context,{Function(BuildContext)? onchange}) async {
  Widget okButton = InkWell(
    onTap: () {
      Get.back();
    },
    child: Container(
      height: 45,
      width: double.infinity,
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Center(
        child: Text("No Internet",
            style: TextStyle(fontSize: 20, color: Colors.white)),
      ),
    ),
  );
  Dialog alert = Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: EdgeInsets.zero,
    child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20,vertical: 50),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Lottie.asset(
                  'assets/lottie/nointernet.json',
                  repeat: true,
                  fit: BoxFit.fill,
                  height: 70.h,
                  width: 70.h
              ),
            ),
            okButton
          ],
        )),
  );
  // show the dialog
  showDialog(
    context: context,
    builder: (BuildContext context) {
      onchange!(context);
      return alert;
    },
  );
}

Future<void>  errorDialog(BuildContext context, {required String title, Function()? onTap}) async {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.transparent,
        content: Container(
            padding:  EdgeInsets.symmetric(horizontal: 20.h, vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(appName,
                        style: TextStyle(
                            fontSize: 20.h, fontWeight: FontWeight.w600)),
                  ],
                ),
                SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(title,
                          style:  TextStyle(
                              fontSize: 14.h, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Get.back();
                    if(onTap != null){
                      onTap!.call();
                    }
                  },
                  child: Container(
                    margin:  EdgeInsets.only(top: 20.h),
                    padding:  EdgeInsets.symmetric(horizontal: 10.h, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child:  Text("OK",
                        style:
                        TextStyle(fontSize: 16.h, color: Colors.white)),
                  ),
                ),
              ],
            )),
      );
    },
  );
}

Future<void>  confirmationDialog(BuildContext context, {required String title,  Function()? onOkTap,  Function()? onNoTap}) async {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: Colors.transparent,
        content: Container(
            padding:  EdgeInsets.symmetric(horizontal: 20.h, vertical: 20.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(appName,
                        style: TextStyle(
                            fontSize: 20.h, fontWeight: FontWeight.w600)),
                  ],
                ),
                SizedBox(height: 15.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(title,
                          textAlign: TextAlign.center,
                          style:  TextStyle(
                              fontSize: 14.h, fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  InkWell(
                    onTap: () {
                      Get.back();
                      if(onNoTap != null){
                        onNoTap!.call();
                      }
                    },
                    child: Container(
                      margin:  EdgeInsets.only(top: 20.h),
                      padding:  EdgeInsets.symmetric(horizontal: 10.h, vertical: 2.h),
                      decoration: BoxDecoration(
                        border: Border.all(color: blackColor , width: 1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child:  Text("No",
                          style:
                          TextStyle(fontSize: 16.h, color: Colors.black)),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Get.back();
                      if(onOkTap != null){
                        onOkTap!.call();
                      }
                    },
                    child: Container(
                      margin:  EdgeInsets.only(top: 20.h),
                      padding:  EdgeInsets.symmetric(horizontal: 10.h, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: primaryColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child:  Text("Yes",
                          style:
                          TextStyle(fontSize: 16.h, color: Colors.white)),
                    ),
                  ),
                ],)
              ],
            )),
      );
    },
  );
}

