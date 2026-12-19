import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/locale_controller.dart';
import '../services/voice_guide.dart';
import '../../features/attendance/controllers/attendance_controller.dart';
import '../../features/appeals/appeals_controller.dart';
import '../../features/inbox/inbox_controller.dart';
import '../../features/privacy/privacy_controller.dart';
import '../../features/setup/phone_setup.dart';
import '../../features/spot_checks/spot_check_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(LocaleController(),    permanent: true);
    Get.put(VoiceGuide(),          permanent: true);
    Get.put(AuthController(),      permanent: true);
    Get.put(NavigationController(), permanent: true);
    Get.put(AttendanceController(), permanent: true);
    Get.put(PrivacyController(),   permanent: true);
    Get.put(SpotCheckController(), permanent: true);
    Get.put(InboxController(),     permanent: true);
    Get.put(AppealsController(),   permanent: true);
    Get.put(PhoneSetupController(), permanent: true);
  }
}
