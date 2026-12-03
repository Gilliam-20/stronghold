import 'package:get/get.dart';

import '../../../data/repositories/social_repository.dart';
import '../controllers/shell_controller.dart';
import '../controllers/social_controller.dart';

class SocialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SocialRepository>(() => SocialRepository(), fenix: true);
    // Permanent: pushed screens (stories, chats, post detail) all share it.
    if (!Get.isRegistered<SocialController>()) {
      Get.put<SocialController>(SocialController(Get.find()), permanent: true);
    }
    Get.lazyPut<ShellController>(() => ShellController());
  }
}
