import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Notifications, grouped Today / This week / Earlier. Streak milestones
/// show up here alongside fuel, comments, follows and mentions.
class ActivityView extends StatelessWidget {
  const ActivityView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.concrete,
        surfaceTintColor: Colors.transparent,
        title: Text('Activity', style: AppTextStyles.titleCard(size: 22)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Obx(() {
            final now = DateTime.now();
            final groups = <String, List<Activity>>{'Today': [], 'This week': [], 'Earlier': []};
            for (final a in s.activity) {
              final d = now.difference(a.createdAt).inDays;
              groups[d < 1 ? 'Today' : (d < 7 ? 'This week' : 'Earlier')]!.add(a);
            }
            return ListView(children: [
              for (final e in groups.entries)
                if (e.value.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                    child: Text(e.key, style: AppTextStyles.bodyStrong(size: 16)),
                  ),
                  for (final a in e.value) _ActivityTile(activity: a),
                ],
              const SizedBox(height: 24),
            ]);
          }),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final a = activity;

    if (a.type == ActivityType.milestone) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.caution.withValues(alpha: 0.4)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: storyRingGradient),
            child: const Icon(Icons.local_fire_department_rounded, color: AppColors.onCaution),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(a.text, style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.35))),
          Text(SocialFormat.ago(a.createdAt), style: AppTextStyles.caption(size: 12)),
        ]),
      );
    }

    final actor = s.user(a.actorId);
    final post = a.postId == null ? null : s.postById(a.postId!);
    final verb = switch (a.type) {
      ActivityType.fuel => ' fuelled your post.',
      ActivityType.comment => ' commented: ${a.text}',
      ActivityType.follow => ' started following you.',
      ActivityType.mention => ' mentioned you: ${a.text}',
      ActivityType.milestone => '',
    };

    Widget trailing;
    if (a.type == ActivityType.follow) {
      trailing = Obx(() {
        final f = s.following.contains(actor.id);
        return FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: f ? AppColors.surfaceAlt : AppColors.caution,
            foregroundColor: f ? AppColors.bone : AppColors.onCaution,
            minimumSize: const Size(96, 34),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: () => s.toggleFollow(actor.id),
          child: Text(f ? 'Following' : 'Follow back', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        );
      });
    } else if (post != null) {
      trailing = GestureDetector(
        onTap: () => SocialNav.post(post),
        child: SizedBox(width: 46, height: 46, child: PostThumb(post: post)),
      );
    } else {
      trailing = const SizedBox.shrink();
    }

    return InkWell(
      onTap: () => post != null ? SocialNav.post(post) : SocialNav.profile(actor.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(children: [
          Obx(() => SocialAvatar(
                url: actor.avatar,
                size: 46,
                ring: s.userHasUnseenStory(actor.id) ? true : null,
                onTap: () => SocialNav.profile(actor.id),
              )),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: actor.username, style: const TextStyle(fontWeight: FontWeight.w700)),
                TextSpan(text: verb),
                TextSpan(text: ' ${SocialFormat.ago(a.createdAt)}', style: const TextStyle(color: AppColors.fogDim)),
              ]),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.35),
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ]),
      ),
    );
  }
}
