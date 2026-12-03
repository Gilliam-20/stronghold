import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Bottom-tab state for the app shell.
///
/// Tabs: 0 Home, 1 Explore, 2 Sparks, 3 Profile. "Create" isn't a tab: it
/// opens full screen on top, like most photo apps.
class ShellController extends GetxController {
  final tab = 0.obs;
  final feedScroll = ScrollController();

  void select(int i) {
    // Tapping Home while already on Home scrolls back to the top.
    if (i == 0 && tab.value == 0 && feedScroll.hasClients) {
      feedScroll.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic);
    }
    tab.value = i;
  }

  void goHomeTop() {
    tab.value = 0;
    if (feedScroll.hasClients) feedScroll.jumpTo(0);
  }

  @override
  void onClose() {
    feedScroll.dispose();
    super.onClose();
  }
}
