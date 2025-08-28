import '../../presentation/auth_screen/model/user_model.dart';

class FirestoreDebugHelper {
  static void debugUserData(UserModel user) {
    print('🔍 === USER DATA DEBUG ===');
    print('👤 UID: ${user.uid}');
    print('📱 Phone: ${user.phoneNumber}');
    print('📧 Email: ${user.email}');
    print('👥 Display Name: ${user.displayName}');
    print('🕐 Created: ${user.createdAt}');
    print('🕐 Last Login: ${user.lastLoginAt}');
    print('✅ Phone Verified: ${user.isPhoneVerified}');
    print('📊 Translations: ${user.totalTranslations}');
    print('⏱️ Minutes Used: ${user.minutesUsed}');
    print('🔍 === END DEBUG ===');
  }
}
