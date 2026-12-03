import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// Direct messages list, with an "Accountability partners" row on top
/// (the people you follow who have a live streak).
class InboxView extends StatelessWidget {
  const InboxView({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.concrete,
        surfaceTintColor: Colors.transparent,
        title: UsernameText(s.me, size: 19),
        actions: [
          IconButton(
            tooltip: 'New message',
            onPressed: () => _newMessage(context),
            icon: const Icon(Icons.edit_square, color: AppColors.bone),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Obx(() {
            final ids = s.conversationOrder;
            final partners = s.following.toList();
            return ListView(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text('ACCOUNTABILITY PARTNERS', style: AppTextStyles.eyebrow(size: 10.5)),
              ),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  children: [
                    for (final id in partners)
                      GestureDetector(
                        onTap: () => SocialNav.chat(id),
                        child: SizedBox(
                          width: 78,
                          child: Column(children: [
                            Stack(children: [
                              SocialAvatar(url: s.user(id).avatar, size: 62),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppColors.caution,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.concrete, width: 2),
                                  ),
                                  child: Text('${s.user(id).streak}',
                                      style: const TextStyle(color: AppColors.onCaution, fontSize: 10, fontWeight: FontWeight.w800)),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 6),
                            Text(s.user(id).name.split(' ').first,
                                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption(color: AppColors.bone, size: 12)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('Messages', style: AppTextStyles.bodyStrong(size: 16)),
              ),
              for (final id in ids) _thread(s, id),
            ]);
          }),
        ),
      ),
    );
  }

  Widget _thread(SocialController s, String id) {
    final u = s.user(id);
    final msgs = s.conversations[id]!;
    final unread = s.unreadChats.contains(id);
    final last = msgs.isEmpty ? null : msgs.last;
    final preview = last == null
        ? 'Say hi 👋'
        : '${last.fromMe ? 'You: ' : ''}${last.sharedPostId != null && last.text.isEmpty ? 'Sent a post' : last.text}';
    return ListTile(
      onTap: () => SocialNav.chat(id),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: SocialAvatar(url: u.avatar, size: 54, ring: s.userHasUnseenStory(id) ? true : null),
      title: Text(u.name, style: TextStyle(color: AppColors.bone, fontWeight: unread ? FontWeight.w800 : FontWeight.w500)),
      subtitle: Text(
        '$preview · ${last == null ? '' : SocialFormat.ago(last.at)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: unread ? AppColors.bone : AppColors.fog, fontWeight: unread ? FontWeight.w600 : FontWeight.w400),
      ),
      trailing: unread
          ? Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.caution, shape: BoxShape.circle))
          : const Icon(Icons.photo_camera_outlined, color: AppColors.fog),
    );
  }

  void _newMessage(BuildContext context) {
    final s = Get.find<SocialController>();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('New message', style: AppTextStyles.bodyStrong(size: 16), textAlign: TextAlign.center),
          ),
          for (final u in s.users.values.where((u) => !s.isMe(u.id)))
            ListTile(
              leading: SocialAvatar(url: u.avatar, size: 42),
              title: UsernameText(u),
              subtitle: Text(u.name, style: const TextStyle(color: AppColors.fog)),
              onTap: () {
                Navigator.pop(ctx);
                SocialNav.chat(u.id);
              },
            ),
        ]),
      ),
    );
  }
}
