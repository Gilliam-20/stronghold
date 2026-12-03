import 'package:get/get.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/social/bindings/social_binding.dart';
import '../modules/social/views/shell_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = [
    GetPage(
      name: AppRoutes.app,
      page: () => const ShellView(),
      binding: SocialBinding(),
    ),
    GetPage(
      name: AppRoutes.gym,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
