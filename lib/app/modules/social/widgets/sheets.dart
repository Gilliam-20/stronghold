import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/social_format.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import '../views/chat_view.dart';
import '../views/post_detail_view.dart';
import '../views/profile_view.dart';
import 'social_ui.dart';

/// Navigation and bottom-sheet entry points used across screens.
class SocialNav {
  SocialNav._();

  static SocialController get _s => Get.find<SocialController>();

  static void profile(String userId) =>
      Get.to(() => ProfileView(userId: userId), routeName: '/u/${_s.user(userId).username}', preventDuplicates: false);

  static void post(Post post) => Get.to(() => PostDetailView(postId: post.id), routeName: '/p/${post.id}', preventDuplicates: false);

  static void chat(String userId) {
    _s.openChat(userId);
    Get.to(() => ChatView(userId: userId), routeName: '/chat/$userId', preventDuplicates: false);
  }

  static Future<void> comments(Post post) => _sheet(CommentsSheet(postId: post.id), tall: true);

  static Future<void> share(Post post) => _sheet(ShareSheet(postId: post.id));

  static Future<void> more(Post post) => _sheet(_MoreSheet(post: post));

  static Future<void> _sheet(Widget child, {bool tall = false}) {
    return showModalBottomSheet<void>(
      context: Get.context!,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => tall
          ? FractionallySizedBox(heightFactor: 0.82, child: child)
          : child,
    );
  }

  static void toast(String text) {
    Get.rawSnackbar(
      messageText: Text(text, style: AppTextStyles.bodyStrong(size: 14)),
      backgroundColor: AppColors.surfaceAlt,
      margin: const EdgeInsets.all(12),
      borderRadius: 10,
      duration: const Duration(seconds: 2),
      maxWidth: 480,
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10, bottom: 6),
        width: 40,
        height: 4,
        decoration: BoxDecoration(color: AppColors.hairlineStrong, borderRadius: BorderRadius.circular(2)),
      );
}

// ------------------------------------------------------------------ comments

class CommentsSheet extends StatefulWidget {
  const CommentsSheet({super.key, required this.postId});
  final String postId;

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _s = Get.find<SocialController>();
  final _text = TextEditingController();
  final _focus = FocusNode();

  static const _quick = ['🔥', '💪', '👏', '🙌', '💯', '🙏', '⚡', '🏆'];

  void _send() {
    _s.addComment(widget.postId, _text.text);
    _text.clear();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(children: [
        const _Grabber(),
        Text('Comments', style: AppTextStyles.bodyStrong(size: 15)),
        const SizedBox(height: 10),
        const Divider(height: 1),
        Expanded(
          child: Obx(() {
            final list = _s.commentsFor(widget.postId);
            if (list.isEmpty) {
              return const SingleChildScrollView(
                child: EmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No comments yet',
                  subtitle: 'Be the first to cheer them on.',
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: list.length,
              itemBuilder: (context, i) => _CommentTile(comment: list[i]),
            );
          }),
        ),
        const Divider(height: 1),
        SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (final e in _quick)
                GestureDetector(
                  onTap: () {
                    _text.text += e;
                    _focus.requestFocus();
                  },
                  child: Text(e, style: const TextStyle(fontSize: 24)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          child: Row(children: [
            SocialAvatar(url: _s.me.avatar, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _text,
                focusNode: _focus,
                onSubmitted: (_) => _send(),
                style: AppTextStyles.body(color: AppColors.bone, size: 15),
                decoration: InputDecoration(
                  hintText: 'Add some encouragement…',
                  hintStyle: AppTextStyles.body(size: 15),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.hairlineStrong)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.hairlineStrong)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppColors.caution)),
                  suffixIcon: ValueListenableBuilder(
                    valueListenable: _text,
                    builder: (context, v, _) => TextButton(
                      onPressed: v.text.trim().isEmpty ? null : _send,
                      child: Text('Post', style: TextStyle(
                        color: v.text.trim().isEmpty ? AppColors.cautionDim.withValues(alpha: 0.5) : AppColors.caution,
                        fontWeight: FontWeight.w700,
                      )),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile({required this.comment});
  final Comment comment;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final author = s.user(comment.authorId);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SocialAvatar(url: author.avatar, size: 34, onTap: () {
          Get.back();
          SocialNav.profile(author.id);
        }),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: UsernameText(author, size: 13)),
              const SizedBox(width: 6),
              Text(SocialFormat.ago(comment.createdAt), style: AppTextStyles.caption(size: 12)),
            ]),
            const SizedBox(height: 2),
            Text(comment.text, style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.35)),
            const SizedBox(height: 4),
            Text('Reply', style: AppTextStyles.caption(size: 12).copyWith(fontWeight: FontWeight.w600)),
          ]),
        ),
        Obx(() {
          final liked = s.likedComments.contains(comment.id);
          return GestureDetector(
            onTap: () => s.toggleCommentLike(comment.id),
            child: Column(children: [
              Icon(liked ? Icons.local_fire_department_rounded : Icons.local_fire_department_outlined,
                  size: 18, color: liked ? AppColors.caution : AppColors.fog),
              Text('${comment.likes + (liked ? 1 : 0)}', style: AppTextStyles.caption(size: 11)),
            ]),
          );
        }),
      ]),
    );
  }
}

// --------------------------------------------------------------------- share

class ShareSheet extends StatefulWidget {
  const ShareSheet({super.key, required this.postId});
  final String postId;

  @override
  State<ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<ShareSheet> {
  final _s = Get.find<SocialController>();
  final _picked = <String>{};
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final people = [
      ..._s.conversationOrder,
      ..._s.following.where((id) => !_s.conversations.containsKey(id)),
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const _Grabber(),
        Text('Send to a friend who needs this', style: AppTextStyles.bodyStrong(size: 15)),
        const SizedBox(height: 12),
        SizedBox(
          height: 250,
          child: GridView.count(
            crossAxisCount: 4,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            childAspectRatio: 0.78,
            children: [
              for (final id in people)
                GestureDetector(
                  onTap: () => setState(() => _picked.contains(id) ? _picked.remove(id) : _picked.add(id)),
                  child: Column(children: [
                    Stack(children: [
                      SocialAvatar(url: _s.user(id).avatar, size: 60),
                      if (_picked.contains(id))
                        const Positioned(
                          right: 0,
                          bottom: 0,
                          child: CircleAvatar(
                            radius: 11,
                            backgroundColor: AppColors.caution,
                            child: Icon(Icons.check, size: 15, color: AppColors.onCaution),
                          ),
                        ),
                    ]),
                    const SizedBox(height: 6),
                    Text(_s.user(id).name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.caption(color: AppColors.bone)),
                  ]),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        if (_picked.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _ShareAction(icon: Icons.link_rounded, label: 'Copy link', onTap: () {
                Get.back();
                SocialNav.toast('Link copied');
              }),
              _ShareAction(icon: Icons.add_circle_outline_rounded, label: 'Add to story', onTap: () {
                final p = _s.postById(widget.postId);
                if (p?.cover != null) {
                  _s.myStories.add(Story(id: 'sh${DateTime.now().microsecondsSinceEpoch}', image: p!.cover!, createdAt: DateTime.now(), text: p.quote));
                }
                Get.back();
                SocialNav.toast('Added to your story');
              }),
              _ShareAction(icon: Icons.ios_share_rounded, label: 'Share to…', onTap: () {
                Get.back();
                SocialNav.toast('Share sheet would open here');
              }),
            ]),
          )
        else
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              TextField(
                controller: _note,
                style: AppTextStyles.body(color: AppColors.bone, size: 15),
                decoration: InputDecoration(
                  hintText: 'Write a message…',
                  hintStyle: AppTextStyles.body(size: 15),
                  border: InputBorder.none,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.caution,
                    foregroundColor: AppColors.onCaution,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    for (final id in _picked) {
                      _s.sendMessage(id, _note.text, sharedPostId: widget.postId);
                    }
                    Get.back();
                    SocialNav.toast('Sent to ${_picked.length} ${_picked.length == 1 ? 'person' : 'people'}');
                  },
                  child: Text(_picked.length == 1 ? 'SEND' : 'SEND SEPARATELY', style: AppTextStyles.button()),
                ),
              ),
            ]),
          ),
      ]),
    );
  }
}

class _ShareAction extends StatelessWidget {
  const _ShareAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        CircleAvatar(radius: 26, backgroundColor: AppColors.surfaceAlt, child: Icon(icon, color: AppColors.bone)),
        const SizedBox(height: 6),
        Text(label, style: AppTextStyles.caption(color: AppColors.bone)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------- more

class _MoreSheet extends StatelessWidget {
  const _MoreSheet({required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final author = s.user(post.authorId);
    Widget item(IconData icon, String label, VoidCallback onTap, {Color color = AppColors.bone}) => ListTile(
          leading: Icon(icon, color: color),
          title: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w500)),
          onTap: () {
            Get.back();
            onTap();
          },
        );
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const _Grabber(),
        Obx(() => item(
              s.saved.contains(post.id) ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              s.saved.contains(post.id) ? 'Remove from saved' : 'Save',
              () => s.toggleSave(post.id),
            )),
        item(Icons.person_outline_rounded, 'About this account', () => SocialNav.profile(author.id)),
        if (!s.isMe(author.id))
          Obx(() => item(
                s.following.contains(author.id) ? Icons.person_remove_outlined : Icons.person_add_alt_1_outlined,
                s.following.contains(author.id) ? 'Unfollow' : 'Follow',
                () => s.toggleFollow(author.id),
              )),
        item(Icons.visibility_off_outlined, 'Not interested', () => SocialNav.toast("Got it. You'll see fewer posts like this.")),
        if (!s.isMe(author.id))
          item(Icons.flag_outlined, 'Report', () => SocialNav.toast('Thanks for keeping this space positive.'), color: AppColors.error),
        const SizedBox(height: 8),
      ]),
    );
  }
}

/// Shows "Fuelled by X and N others" with a small avatar.
class FuelLine extends StatelessWidget {
  const FuelLine({super.key, required this.post});
  final Post post;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    return Obx(() {
      final count = s.fuelCount(post);
      return Text.rich(
        TextSpan(children: [
          TextSpan(text: SocialFormat.grouped(count), style: const TextStyle(fontWeight: FontWeight.w700)),
          const TextSpan(text: ' fuel'),
        ]),
        style: AppTextStyles.body(color: AppColors.bone, size: 14).copyWith(height: 1.3),
      );
    });
  }
}
