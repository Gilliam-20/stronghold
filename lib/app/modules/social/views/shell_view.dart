import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../controllers/shell_controller.dart';
import '../controllers/social_controller.dart';
import '../widgets/social_ui.dart';
import 'activity_view.dart';
import 'create_view.dart';
import 'explore_view.dart';
import 'feed_view.dart';
import 'inbox_view.dart';
import 'profile_view.dart';
import 'sparks_view.dart';

/// App shell. Phones get a bottom tab bar (Home, Explore, Create, Sparks,
/// Profile). Wider screens get a left rail with the same destinations plus
/// Messages and Activity, and the feed sits in a centred column.
class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = !Responsive.isMobile(context);
    final pages = [
      FeedView(showTopBar: !wide),
      const ExploreView(),
      const SparksView(),
      const ProfileView(userId: SocialController.meId),
    ];

    final body = Obx(() => IndexedStack(index: controller.tab.value, children: [
          for (var i = 0; i < pages.length; i++)
            i == 0 || i == 1
                ? Center(child: ConstrainedBox(constraints: BoxConstraints(maxWidth: i == 0 ? 520 : 940), child: pages[i]))
                : pages[i],
        ]));

    if (wide) {
      return Scaffold(
        body: Row(children: [
          _SideRail(expanded: Responsive.isDesktop(context)),
          const VerticalDivider(width: 1),
          Expanded(child: SafeArea(child: body)),
        ]),
      );
    }

    return Scaffold(
      body: SafeArea(bottom: false, child: body),
      bottomNavigationBar: const _BottomBar(),
    );
  }
}

class _BottomBar extends GetView<ShellController> {
  const _BottomBar();

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Obx(() {
      final t = controller.tab.value;
      final dark = t == 2; // Sparks is full-bleed black.
      Widget item(int tab, IconData off, IconData on) => Expanded(
            child: InkResponse(
              onTap: () => controller.select(tab),
              child: SizedBox(
                height: 52,
                child: Icon(t == tab ? on : off, size: 28, color: dark ? Colors.white : AppColors.bone),
              ),
            ),
          );
      return Container(
        decoration: BoxDecoration(
          color: dark ? Colors.black : AppColors.concrete,
          border: const Border(top: BorderSide(color: AppColors.hairline, width: 0.5)),
        ),
        child: SafeArea(
          top: false,
          child: Row(children: [
            item(0, Icons.home_outlined, Icons.home_rounded),
            item(1, Icons.search_rounded, Icons.manage_search_rounded),
            Expanded(
              child: InkResponse(
                onTap: CreateView.open,
                child: SizedBox(
                  height: 52,
                  child: Center(
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(color: AppColors.caution, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.add_rounded, color: AppColors.onCaution, size: 24),
                    ),
                  ),
                ),
              ),
            ),
            item(2, Icons.bolt_outlined, Icons.bolt_rounded),
            Expanded(
              child: InkResponse(
                onTap: () => controller.select(3),
                child: SizedBox(
                  height: 52,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: t == 3 ? (dark ? Colors.white : AppColors.bone) : Colors.transparent, width: 1.5),
                      ),
                      child: SocialAvatar(url: s.me.avatar, size: 26),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
    });
  }
}

class _SideRail extends GetView<ShellController> {
  const _SideRail({required this.expanded});
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return SizedBox(
      width: expanded ? 240 : 76,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
          child: Obx(() {
            final t = controller.tab.value;
            Widget item(IconData off, IconData on, String label, VoidCallback onTap, {bool active = false, Widget? icon, bool badge = false}) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Tooltip(
                  message: expanded ? '' : label,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    hoverColor: AppColors.surfaceAlt,
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Stack(clipBehavior: Clip.none, children: [
                          icon ?? Icon(active ? on : off, size: 27, color: AppColors.bone),
                          if (badge)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 9,
                                height: 9,
                                decoration: const BoxDecoration(color: AppColors.rust, shape: BoxShape.circle),
                              ),
                            ),
                        ]),
                        if (expanded) ...[
                          const SizedBox(width: 16),
                          Text(label,
                              style: TextStyle(color: AppColors.bone, fontSize: 16, fontWeight: active ? FontWeight.w800 : FontWeight.w400)),
                        ],
                      ]),
                    ),
                  ),
                ),
              );
            }

            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 0, 28),
                child: expanded
                    ? const Wordmark(size: 20)
                    : Container(width: 10, height: 26, color: AppColors.caution),
              ),
              item(Icons.home_outlined, Icons.home_rounded, 'Home', () => controller.select(0), active: t == 0),
              item(Icons.search_rounded, Icons.manage_search_rounded, 'Explore', () => controller.select(1), active: t == 1),
              item(Icons.bolt_outlined, Icons.bolt_rounded, 'Sparks', () => controller.select(2), active: t == 2),
              item(Icons.send_outlined, Icons.send_rounded, 'Messages', () => Get.to(() => const InboxView(), routeName: '/inbox'),
                  badge: s.unreadChats.isNotEmpty),
              item(Icons.local_fire_department_outlined, Icons.local_fire_department_rounded, 'Activity', () {
                s.hasNewActivity.value = false;
                Get.to(() => const ActivityView(), routeName: '/activity');
              }, badge: s.hasNewActivity.value),
              item(Icons.add_box_outlined, Icons.add_box_rounded, 'Create', CreateView.open),
              item(Icons.person_outline, Icons.person, 'Profile', () => controller.select(3),
                  active: t == 3, icon: SocialAvatar(url: s.me.avatar, size: 27)),
              const Spacer(),
              if (expanded)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('🔥 ${s.myStreak}-day streak', style: AppTextStyles.dataSmall(color: AppColors.caution, size: 12)),
                ),
            ]);
          }),
        ),
      ),
    );
  }
}
