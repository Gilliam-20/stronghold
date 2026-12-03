import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/social/social_models.dart';
import '../controllers/social_controller.dart';
import '../widgets/sheets.dart';
import '../widgets/social_ui.dart';

/// One DM thread. Shared posts render as a small card inside the bubble.
class ChatView extends StatefulWidget {
  const ChatView({super.key, required this.userId});
  final String userId;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final _s = Get.find<SocialController>();
  final _text = TextEditingController();

  static const _prompts = ['Did you train today? 💪', 'Proud of you 🔥', 'Check-in time ⏰', "What's your one goal today?"];

  void _send([String? t]) {
    _s.sendMessage(widget.userId, t ?? _text.text);
    _text.clear();
  }

  @override
  void dispose() {
    _s.unreadChats.remove(widget.userId);
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = _s.user(widget.userId);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.concrete,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: GestureDetector(
          onTap: () => SocialNav.profile(u.id),
          child: Row(children: [
            SocialAvatar(url: u.avatar, size: 34),
            const SizedBox(width: 10),
            Flexible(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                UsernameText(u, size: 15),
                Text('🔥 ${u.streak}-day streak', style: AppTextStyles.caption(size: 12)),
              ]),
            ),
          ]),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(children: [
            Expanded(
              child: Obx(() {
                final msgs = (_s.conversations[widget.userId] ?? const <Message>[]).reversed.toList();
                if (msgs.isEmpty) {
                  return ListView(reverse: true, children: [
                    Column(children: [
                      const SizedBox(height: 40),
                      SocialAvatar(url: u.avatar, size: 90),
                      const SizedBox(height: 10),
                      Text(u.name, style: AppTextStyles.titleCard(size: 20)),
                      Text('${u.username} · Stronghold', style: AppTextStyles.caption(size: 13)),
                      const SizedBox(height: 16),
                      Text('Start with some encouragement.', style: AppTextStyles.body(size: 14)),
                    ]),
                  ]);
                }
                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: msgs.length,
                  itemBuilder: (context, i) => _Bubble(message: msgs[i]),
                );
              }),
            ),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                children: [
                  for (final p in _prompts)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ActionChip(
                        label: Text(p),
                        onPressed: () => _send(p),
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.hairlineStrong),
                        labelStyle: const TextStyle(color: AppColors.bone, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: TextField(
                  controller: _text,
                  onSubmitted: (_) => _send(),
                  style: AppTextStyles.body(color: AppColors.bone, size: 15),
                  decoration: InputDecoration(
                    hintText: 'Message…',
                    hintStyle: AppTextStyles.body(size: 15),
                    filled: true,
                    fillColor: AppColors.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(26), borderSide: BorderSide.none),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.all(6),
                      child: CircleAvatar(
                        backgroundColor: AppColors.caution,
                        child: Icon(Icons.photo_camera_rounded, size: 18, color: AppColors.onCaution),
                      ),
                    ),
                    suffixIcon: ValueListenableBuilder(
                      valueListenable: _text,
                      builder: (context, v, _) => v.text.trim().isEmpty
                          ? IconButton(onPressed: () => _send('🔥'), icon: const Text('🔥', style: TextStyle(fontSize: 22)))
                          : TextButton(
                              onPressed: _send,
                              child: const Text('Send', style: TextStyle(color: AppColors.caution, fontWeight: FontWeight.w700)),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final Message message;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SocialController>();
    final me = message.fromMe;
    final shared = message.sharedPostId == null ? null : s.postById(message.sharedPostId!);
    final emojiOnly = message.text.runes.length <= 2 && !RegExp(r'[A-Za-z0-9]').hasMatch(message.text) && shared == null;

    return Align(
      alignment: me ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Column(crossAxisAlignment: me ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
            if (shared != null)
              GestureDetector(
                onTap: () => SocialNav.post(shared),
                child: Container(
                  width: 220,
                  margin: const EdgeInsets.only(bottom: 4),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        SocialAvatar(url: s.user(shared.authorId).avatar, size: 24),
                        const SizedBox(width: 8),
                        Flexible(child: UsernameText(s.user(shared.authorId), size: 13)),
                      ]),
                    ),
                    AspectRatio(aspectRatio: 1, child: PostThumb(post: shared)),
                  ]),
                ),
              ),
            if (message.text.isNotEmpty)
              emojiOnly
                  ? Text(message.text, style: const TextStyle(fontSize: 40))
                  : Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: me ? AppColors.caution : AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        message.text,
                        style: TextStyle(color: me ? AppColors.onCaution : AppColors.bone, fontSize: 15, height: 1.3),
                      ),
                    ),
          ]),
        ),
      ),
    );
  }
}
