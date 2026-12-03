import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../controllers/shell_controller.dart';
import '../controllers/social_controller.dart';
import '../widgets/post_card.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';
import 'activity_view.dart';
import 'inbox_view.dart';
import 'story_viewer_view.dart';

/// Home: wordmark bar, story tray, Daily Fuel check-in, then the feed with a
/// "Suggested for you" rail slotted in after the second post.
class FeedView extends StatelessWidget {
  const FeedView({super.key, this.showTopBar = true});

  /// False on wide layouts, where the side rail carries the same actions.
  final bool showTopBar;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final shell = Get.find<ShellController>();
    return CustomScrollView(
      controller: shell.feedScroll,
      slivers: [
        if (showTopBar)
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.concrete,
            surfaceTintColor: Colors.transparent,
            titleSpacing: 16,
            title: const Wordmark(),
            actions: [
              Obx(() => _BadgeIcon(
                    icon: Icons.local_fire_department_outlined,
                    dot: s.hasNewActivity.value,
                    tooltip: 'Activity',
                    onTap: () {
                      s.hasNewActivity.value = false;
                      Get.to(() => const ActivityView(), routeName: '/activity');
                    },
                  )),
              Obx(() => _BadgeIcon(
                    icon: Icons.send_outlined,
                    count: s.unreadChats.length,
                    tooltip: 'Messages',
                    onTap: () => Get.to(() => const InboxView(), routeName: '/inbox'),
                  )),
              const SizedBox(width: 6),
            ],
          ),
        const SliverToBoxAdapter(child: StoryTray()),
        const SliverToBoxAdapter(child: Divider(height: 1)),
        const SliverToBoxAdapter(child: DailyFuelCard()),
        Obx(() {
          final posts = s.feedPosts;
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                if (i == 2) return const SuggestedRail();
                final post = posts[i > 2 ? i - 1 : i];
                return PostCard(key: ValueKey(post.id), post: post);
              },
              childCount: posts.length + (posts.length >= 2 ? 1 : 0),
            ),
          );
        }),
        const SliverToBoxAdapter(child: _CaughtUp()),
      ],
    );
  }
}

class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: size * 0.38,
        height: size * 0.95,
        color: AppColors.caution,
        margin: const EdgeInsets.only(right: 8),
      ),
      Text('STRONGHOLD', style: AppTextStyles.headline(size: size).copyWith(letterSpacing: -0.5)),
    ]);
  }
}

class _BadgeIcon extends StatelessWidget {
  const _BadgeIcon({required this.icon, required this.onTap, required this.tooltip, this.dot = false, this.count = 0});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final bool dot;
  final int count;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Stack(clipBehavior: Clip.none, children: [
        Icon(icon, size: 27, color: AppColors.bone),
        if (count > 0)
          Positioned(
            right: -6,
            top: -5,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: AppColors.rust, borderRadius: BorderRadius.circular(9)),
              child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
            ),
          )
        else if (dot)
          Positioned(
            right: 0,
            top: 0,
            child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.rust, shape: BoxShape.circle)),
          ),
      ]),
    );
  }
}

/// Horizontal story tray. First bubble is your own ("Your story" / add).
class StoryTray extends StatelessWidget {
  const StoryTray({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return SizedBox(
      height: 112,
      child: Obx(() {
        final groups = s.orderedStoryGroups;
        final hasMine = s.myStories.isNotEmpty;
        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          itemCount: groups.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _bubble(
                label: 'Your story',
                child: Stack(clipBehavior: Clip.none, children: [
                  SocialAvatar(url: s.me.avatar, size: 66, ring: hasMine ? true : null),
                  if (!hasMine)
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.caution,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.concrete, width: 3),
                        ),
                        child: const Icon(Icons.add, size: 18, color: AppColors.onCaution),
                      ),
                    ),
                ]),
                onTap: () {
                  if (hasMine) {
                    StoryViewerView.openMine();
                  } else {
                    SocialNav.toast('Post something from Create and tick "Also add to my story"');
                  }
                },
              );
            }
            final g = groups[i - 1];
            final u = s.user(g.userId);
            return _bubble(
              label: u.username,
              child: SocialAvatar(url: u.avatar, size: 66, ring: !s.groupSeen(g)),
              onTap: () => StoryViewerView.open(groups, i - 1),
            );
          },
        );
      }),
    );
  }

  Widget _bubble({required String label, required Widget child, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(children: [
          SizedBox(height: 78, child: Center(child: child)),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption(color: AppColors.bone, size: 12)),
        ]),
      ),
    );
  }
}

/// Today's quote with a one-tap check-in that builds the streak.
/// This is the app's daily habit hook, standing in for a generic feed banner.
class DailyFuelCard extends StatelessWidget {
  const DailyFuelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.hairline),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(18),
        child: Obx(() {
          final done = s.checkedInToday.value;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text("TODAY'S FUEL", style: AppTextStyles.eyebrow(size: 11)),
              const Spacer(),
              const Icon(Icons.local_fire_department_rounded, size: 18, color: AppColors.caution),
              const SizedBox(width: 4),
              Text('${s.myStreak}-day streak', style: AppTextStyles.dataSmall(color: AppColors.bone, size: 12)),
            ]),
            const SizedBox(height: 12),
            Text(s.todaysFuel, style: AppTextStyles.titleCard(size: 21).copyWith(height: 1.2)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: done ? AppColors.surfaceAlt : AppColors.caution,
                      foregroundColor: done ? AppColors.bone : AppColors.onCaution,
                      disabledBackgroundColor: AppColors.surfaceAlt,
                      disabledForegroundColor: AppColors.bone,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: done
                        ? null
                        : () {
                            s.checkIn();
                            SocialNav.toast('🔥 ${s.myStreak} days. See you tomorrow.');
                          },
                    icon: Icon(done ? Icons.check_rounded : Icons.bolt_rounded, size: 20),
                    label: Text(done ? "CHECKED IN" : "I'M IN TODAY", style: AppTextStyles.button(color: done ? AppColors.bone : AppColors.onCaution, size: 13)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                style: IconButton.styleFrom(side: const BorderSide(color: AppColors.hairlineStrong)),
                tooltip: 'Share today\'s fuel',
                onPressed: () => SocialNav.toast('Today\'s fuel copied, send it to someone'),
                icon: const Icon(Icons.ios_share_rounded, color: AppColors.bone, size: 20),
              ),
            ]),
          ]);
        }),
      ),
    );
  }
}

/// "Suggested for you": accounts you don't follow yet.
class SuggestedRail extends StatelessWidget {
  const SuggestedRail({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Obx(() {
      final list = s.suggestions;
      if (list.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Text('Suggested for your goals', style: AppTextStyles.bodyStrong(size: 15)),
          ),
          SizedBox(
            height: 232,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final u = list[i];
                return Container(
                  width: 160,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.hairline),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(children: [
                    SocialAvatar(url: u.avatar, size: 82, onTap: () => SocialNav.profile(u.id)),
                    const SizedBox(height: 10),
                    UsernameText(u, size: 13),
                    const SizedBox(height: 2),
                    Text('${SocialFormat.compact(u.followers)} followers',
                        style: AppTextStyles.caption(size: 12)),
                    Text('🔥 ${u.streak}-day streak', style: AppTextStyles.caption(size: 12)),
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.caution,
                          foregroundColor: AppColors.onCaution,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () => s.toggleFollow(u.id),
                        child: const Text('Follow', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ]),
                );
              },
            ),
          ),
        ]),
      );
    });
  }
}

class _CaughtUp extends StatelessWidget {
  const _CaughtUp();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 48),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: storyRingGradient),
          child: const Icon(Icons.check_rounded, color: AppColors.onCaution, size: 30),
        ),
        const SizedBox(height: 14),
        Text("You're all caught up", style: AppTextStyles.titleCard(size: 20)),
        const SizedBox(height: 6),
        Text('Now close the app and go do the thing.', style: AppTextStyles.body(size: 14), textAlign: TextAlign.center),
      ]),
    );
  }
}
